import 'dart:convert';

import 'package:aarongonzales01/constants/app_constants.dart';
import 'package:aarongonzales01/helpers/di.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import 'timing_plan.dart';
import 'timing_session.dart';

/// Partitions the local journal by the current authenticated account and API.
String? currentTimingOwner() {
  if (appData.read(kKeyIsLoggedIn) != true ||
      appData.read(kKeyUserRole) != 'organizer') {
    return null;
  }
  final token = appData.read<String>(kKeyAccessToken);
  final parts = token?.split('.');
  if (parts == null || parts.length != 3) return null;

  try {
    final claims =
        jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))))
            as Map<String, dynamic>;
    final id = claims['sub'];
    if (id is int || (id is String && id.isNotEmpty)) return '$url|$id';
  } on FormatException {
    return null;
  } on TypeError {
    return null;
  }
  return null;
}

class TimingJournal {
  TimingJournal._();
  static final instance = TimingJournal._();
  Future<Database>? _database;

  Future<Database> _open() async {
    final location = await getDatabasesPath();
    return openDatabase(
      '$location/race_realm_timing.db',
      version: 3,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
        await db.execute('PRAGMA synchronous = FULL');
      },
      onUpgrade: (db, oldVersion, _) async {
        if (oldVersion < 2) await _createQueue(db);
        if (oldVersion < 3) await _addTimingPlans(db);
      },
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE timing_starts (
            owner TEXT NOT NULL,
            event_slug TEXT NOT NULL,
            run_key TEXT NOT NULL,
            PRIMARY KEY (owner, event_slug)
          )
        ''');
        await db.execute('''
          CREATE TABLE timing_sessions (
            run_key TEXT PRIMARY KEY,
            owner TEXT NOT NULL,
            event_slug TEXT NOT NULL,
            event_title TEXT NOT NULL,
            started_at_ms INTEGER NOT NULL,
            ended_at_ms INTEGER,
            roster TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE timing_captures (
            operation_id TEXT PRIMARY KEY,
            run_key TEXT NOT NULL REFERENCES timing_sessions(run_key),
            elapsed_ms INTEGER NOT NULL CHECK (elapsed_ms >= 0),
            original_attendee_id INTEGER,
            attendee_id INTEGER,
            synced INTEGER NOT NULL DEFAULT 0,
            assignment_synced INTEGER NOT NULL DEFAULT 0,
            UNIQUE(run_key, attendee_id)
          )
        ''');
        await _createQueue(db);
        await _addTimingPlans(db);
      },
    );
  }

  Future<void> _createQueue(Database db) => db.execute('''
    CREATE TABLE timing_queue (
      run_key TEXT NOT NULL REFERENCES timing_sessions(run_key),
      attendee_id INTEGER NOT NULL,
      UNIQUE(run_key, attendee_id)
    )
  ''');

  Future<void> _addTimingPlans(Database db) async {
    final batch = db.batch();
    batch.execute(
      'ALTER TABLE timing_sessions ADD COLUMN official_start_ms INTEGER',
    );
    batch.execute('ALTER TABLE timing_sessions ADD COLUMN lead_device_id TEXT');
    batch.execute('ALTER TABLE timing_sessions ADD COLUMN device_id TEXT');
    batch.execute(
      'ALTER TABLE timing_sessions ADD COLUMN device_count INTEGER',
    );
    batch.execute(
      'ALTER TABLE timing_sessions ADD COLUMN ready_requested_at_ms INTEGER',
    );
    batch.execute(
      'ALTER TABLE timing_captures ADD COLUMN official_elapsed_ms INTEGER',
    );
    batch.execute('CREATE TABLE timing_device (id TEXT PRIMARY KEY)');
    batch.execute('''
      CREATE TABLE timing_plans (
        owner TEXT NOT NULL,
        event_slug TEXT NOT NULL,
        run_key TEXT NOT NULL,
        payload TEXT NOT NULL,
        device_id TEXT NOT NULL,
        clock_offset_ms INTEGER NOT NULL,
        calibrated_at_ms INTEGER NOT NULL,
        PRIMARY KEY (owner, event_slug)
      )
    ''');
    await batch.commit(noResult: true);
  }

  Future<String> deviceId() async {
    final db = await _db;
    return db.transaction((transaction) async {
      final existing = await transaction.query('timing_device');
      if (existing.isNotEmpty) return existing.single['id'] as String;
      final id = const Uuid().v4();
      await transaction.insert('timing_device', {'id': id});
      return id;
    });
  }

  Future<void> savePlan(TimingPlan plan) async {
    final db = await _db;
    await db.insert(
      'timing_plans',
      plan.toRow(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<TimingPlan>> timingPlans(String owner) async {
    final db = await _db;
    final rows = await db.query(
      'timing_plans',
      where: 'owner = ?',
      whereArgs: [owner],
    );
    return rows.map(TimingPlan.fromRow).toList(growable: false);
  }

  Future<TimingSession> openPrepared(TimingSession session) async {
    final db = await _db;
    return db.transaction((transaction) async {
      final matches = await transaction.query(
        'timing_sessions',
        where:
            'owner = ? AND event_slug = ? AND (run_key = ? OR ended_at_ms IS NULL)',
        whereArgs: [session.owner, session.eventSlug, session.runKey],
      );
      if (matches.isNotEmpty) {
        final saved = TimingSession.fromRow(matches.first);
        if (saved.runKey != session.runKey || saved.endedAtMs != null) {
          throw const FormatException(
            'There is already a saved run for this race.',
          );
        }
        if (saved.officialStartMs != session.officialStartMs) {
          throw const FormatException(
            'This phone already saved a different start time.',
          );
        }
        return saved;
      }
      await transaction.insert('timing_sessions', session.toRow());
      return session;
    });
  }

  Future<void> requestStop(TimingSession session, int atMs) async {
    final db = await _db;
    // Both lead and secondary phones use the existing local stop marker.
    final changed = await db.update(
      'timing_sessions',
      {'ready_requested_at_ms': atMs},
      where:
          'owner = ? AND run_key = ? AND ended_at_ms IS NULL AND ready_requested_at_ms IS NULL',
      whereArgs: [session.owner, session.runKey],
    );
    if (changed != 1) throw StateError('Could not save the end of timing.');
  }

  Future<Database> get _db async {
    try {
      return await (_database ??= _open());
    } catch (_) {
      _database = null;
      rethrow;
    }
  }

  Future<String> prepareStart(String owner, String eventSlug) async {
    final db = await _db;
    return db.transaction((transaction) async {
      await transaction.insert('timing_starts', {
        'owner': owner,
        'event_slug': eventSlug,
        'run_key': const Uuid().v4(),
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
      final rows = await transaction.query(
        'timing_starts',
        where: 'owner = ? AND event_slug = ?',
        whereArgs: [owner, eventSlug],
      );
      return rows.single['run_key']! as String;
    });
  }

  Future<void> saveSession(TimingSession session) async {
    final db = await _db;
    await db.transaction((transaction) async {
      await transaction.insert(
        'timing_sessions',
        session.toRow(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
      await transaction.delete(
        'timing_starts',
        where: 'owner = ? AND event_slug = ?',
        whereArgs: [session.owner, session.eventSlug],
      );
    });
  }

  Future<List<TimingSession>> recoverableSessions(String owner) async {
    final db = await _db;
    final rows = await db.rawQuery(
      '''
      SELECT * FROM timing_sessions AS session
      WHERE owner = ?
        AND (ended_at_ms IS NULL OR EXISTS (
          SELECT 1 FROM timing_captures AS capture
          WHERE capture.run_key = session.run_key
            AND (capture.attendee_id IS NULL
              OR capture.synced = 0
              OR (capture.original_attendee_id IS NULL AND capture.assignment_synced = 0))
        ))
      ORDER BY started_at_ms DESC
    ''',
      [owner],
    );
    return rows.map(TimingSession.fromRow).toList(growable: false);
  }

  Future<List<TimingCapture>> captures(String runKey) async {
    final db = await _db;
    final rows = await db.query(
      'timing_captures',
      where: 'run_key = ?',
      whereArgs: [runKey],
      orderBy: 'rowid',
    );
    return rows.map(TimingCapture.fromRow).toList(growable: false);
  }

  Future<List<int>> queuedRunners(String runKey) async {
    final db = await _db;
    return _queueIds(db, runKey);
  }

  Future<List<int>> _queueIds(
    DatabaseExecutor db,
    String runKey, {
    int? limit,
  }) async {
    final rows = await db.query(
      'timing_queue',
      columns: ['attendee_id'],
      where: 'run_key = ?',
      whereArgs: [runKey],
      orderBy: 'rowid',
      limit: limit,
    );
    return rows.map((row) => row['attendee_id']! as int).toList();
  }

  Future<void> enqueue(TimingSession session, int runnerId) async {
    final db = await _db;
    await db.transaction((transaction) async {
      await _requireOpen(transaction, session);
      await transaction.rawInsert(
        '''
        INSERT OR IGNORE INTO timing_queue (run_key, attendee_id)
        SELECT ?, ?
        WHERE NOT EXISTS (
          SELECT 1 FROM timing_captures WHERE run_key = ? AND attendee_id = ?
        )
      ''',
        [session.runKey, runnerId, session.runKey, runnerId],
      );
    });
  }

  Future<void> dequeue(String runKey, int runnerId) async {
    await _removeFromQueue(await _db, runKey, runnerId);
  }

  Future<void> _removeFromQueue(
    DatabaseExecutor db,
    String runKey,
    int runnerId,
  ) async {
    await db.delete(
      'timing_queue',
      where: 'run_key = ? AND attendee_id = ?',
      whereArgs: [runKey, runnerId],
    );
  }

  Future<void> captureQueued(
    TimingSession session,
    int elapsedMs, {
    required bool all,
  }) async {
    final db = await _db;
    await db.transaction((transaction) async {
      await _requireOpen(transaction, session);
      final runners = await _queueIds(
        transaction,
        session.runKey,
        limit: all ? null : 1,
      );
      for (final id in runners) {
        await _capture(transaction, session.runKey, elapsedMs, id);
      }
    });
  }

  Future<void> capture(
    TimingSession session,
    int elapsedMs,
    int? runnerId,
  ) async {
    final db = await _db;
    await db.transaction((transaction) async {
      await _requireOpen(transaction, session);
      await _capture(transaction, session.runKey, elapsedMs, runnerId);
    });
  }

  Future<void> _requireOpen(Transaction db, TimingSession session) async {
    final open = await db.query(
      'timing_sessions',
      columns: ['run_key'],
      where:
          'owner = ? AND run_key = ? AND ended_at_ms IS NULL AND ready_requested_at_ms IS NULL',
      whereArgs: [session.owner, session.runKey],
    );
    if (open.isEmpty) throw StateError('This race is closed.');
  }

  Future<void> _capture(
    Transaction db,
    String runKey,
    int elapsedMs,
    int? runnerId,
  ) async {
    await db.insert('timing_captures', {
      'operation_id': const Uuid().v4(),
      'run_key': runKey,
      'elapsed_ms': elapsedMs,
      'original_attendee_id': runnerId,
      'attendee_id': runnerId,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
    if (runnerId != null) await _removeFromQueue(db, runKey, runnerId);
  }

  Future<void> assign(
    TimingSession session,
    String operationId,
    int runnerId,
  ) async {
    final db = await _db;
    await db.transaction((transaction) async {
      final changed = await transaction.update(
        'timing_captures',
        {'attendee_id': runnerId},
        where: 'run_key = ? AND operation_id = ? AND attendee_id IS NULL',
        whereArgs: [session.runKey, operationId],
      );
      if (changed != 1) throw StateError('This finish is already assigned.');
      await _removeFromQueue(transaction, session.runKey, runnerId);
    });
  }

  Future<void> markSynced(
    String operationId, {
    bool assignment = false,
    int? officialElapsedMs,
  }) async {
    final db = await _db;
    await db.update(
      'timing_captures',
      {
        assignment ? 'assignment_synced' : 'synced': 1,
        'official_elapsed_ms': ?officialElapsedMs,
      },
      where: 'operation_id = ?',
      whereArgs: [operationId],
    );
  }

  Future<void> clearPendingAssignment(String runKey, String operationId) async {
    final db = await _db;
    await db.update(
      'timing_captures',
      {'attendee_id': null},
      where:
          'run_key = ? AND operation_id = ? AND original_attendee_id IS NULL AND assignment_synced = 0',
      whereArgs: [runKey, operationId],
    );
  }

  Future<void> closeSession(TimingSession session, int endedAtMs) async {
    final db = await _db;
    await db.transaction((transaction) async {
      await transaction.update(
        'timing_sessions',
        {'ended_at_ms': endedAtMs},
        where: 'run_key = ?',
        whereArgs: [session.runKey],
      );
      await transaction.delete(
        'timing_plans',
        where: 'owner = ? AND event_slug = ? AND run_key = ?',
        whereArgs: [session.owner, session.eventSlug, session.runKey],
      );
    });
  }
}
