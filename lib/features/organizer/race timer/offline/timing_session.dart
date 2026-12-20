import 'dart:convert';
import 'dart:math';

class TimingRunner {
  const TimingRunner(this.id, this.bib, this.name);

  factory TimingRunner.fromJson(Map<String, dynamic> json) => TimingRunner(
    json['id'] as int,
    json['bib_number']?.toString() ?? '',
    json['name']?.toString() ?? '',
  );

  final int id;
  final String bib;
  final String name;

  Map<String, Object> toJson() => {'id': id, 'bib_number': bib, 'name': name};
}

class TimingSession {
  const TimingSession({
    required this.runKey,
    required this.owner,
    required this.eventSlug,
    required this.eventTitle,
    required this.startedAtMs,
    required this.runners,
    this.endedAtMs,
    this.officialStartMs,
    this.leadDeviceId,
    this.deviceId,
    this.deviceCount,
    this.stopRequestedAtMs,
  });

  factory TimingSession.fromRow(Map<String, Object?> row) {
    final roster = jsonDecode(row['roster']! as String) as List<dynamic>;
    return TimingSession(
      runKey: row['run_key']! as String,
      owner: row['owner']! as String,
      eventSlug: row['event_slug']! as String,
      eventTitle: row['event_title']! as String,
      startedAtMs: row['started_at_ms']! as int,
      endedAtMs: row['ended_at_ms'] as int?,
      officialStartMs: row['official_start_ms'] as int?,
      leadDeviceId: row['lead_device_id'] as String?,
      deviceId: row['device_id'] as String?,
      deviceCount: row['device_count'] as int?,
      stopRequestedAtMs: row['ready_requested_at_ms'] as int?,
      runners: roster
          .map(
            (runner) => TimingRunner.fromJson(runner as Map<String, dynamic>),
          )
          .toList(growable: false),
    );
  }

  final String runKey;
  final String owner;
  final String eventSlug;
  final String eventTitle;
  final int startedAtMs;
  final int? endedAtMs;
  final int? officialStartMs;
  final String? leadDeviceId;
  final String? deviceId;
  final int? deviceCount;
  final int? stopRequestedAtMs;
  bool get prepared => officialStartMs != null;
  bool get isFollower => prepared && leadDeviceId != deviceId;
  final List<TimingRunner> runners;

  Map<String, Object?> toRow() => {
    'run_key': runKey,
    'owner': owner,
    'event_slug': eventSlug,
    'event_title': eventTitle,
    'started_at_ms': startedAtMs,
    'ended_at_ms': endedAtMs,
    'official_start_ms': officialStartMs,
    'lead_device_id': leadDeviceId,
    'device_id': deviceId,
    'device_count': deviceCount,
    'ready_requested_at_ms': stopRequestedAtMs,
    'roster': jsonEncode(runners.map((runner) => runner.toJson()).toList()),
  };
}

class TimingCapture {
  const TimingCapture({
    required this.operationId,
    required this.elapsedMs,
    this.originalAttendeeId,
    this.attendeeId,
    this.synced = false,
    this.assignmentSynced = false,
    this.officialElapsedMs,
  });

  factory TimingCapture.fromRow(Map<String, Object?> row) => TimingCapture(
    operationId: row['operation_id']! as String,
    elapsedMs: row['elapsed_ms']! as int,
    originalAttendeeId: row['original_attendee_id'] as int?,
    attendeeId: row['attendee_id'] as int?,
    synced: row['synced'] == 1,
    assignmentSynced: row['assignment_synced'] == 1,
    officialElapsedMs: row['official_elapsed_ms'] as int?,
  );

  final String operationId;
  final int elapsedMs;
  final int? originalAttendeeId;
  final int? attendeeId;
  final bool synced;
  final bool assignmentSynced;
  final int? officialElapsedMs;

  bool get needsAssignment =>
      originalAttendeeId == null && attendeeId != null && !assignmentSynced;

  bool get pending => !synced || needsAssignment;
}

class TimingClock {
  TimingClock(TimingSession session, {required int lastCaptureMs})
    : _initialMs = max(
        lastCaptureMs,
        (session.endedAtMs ??
                session.stopRequestedAtMs ??
                DateTime.now().millisecondsSinceEpoch) -
            session.startedAtMs,
      ) {
    if (session.endedAtMs == null && session.stopRequestedAtMs == null) {
      _stopwatch.start();
    }
  }

  final int _initialMs;
  final Stopwatch _stopwatch = Stopwatch();
  int? _stoppedMs;

  int get elapsedMs =>
      _stoppedMs ?? _initialMs + _stopwatch.elapsedMilliseconds;

  void stopAt(int elapsedMs) {
    _stopwatch.stop();
    _stoppedMs = elapsedMs;
  }
}

String formatRaceTime(int elapsedMs, {bool exact = false}) {
  final elapsed = Duration(milliseconds: elapsedMs);
  final hours = elapsed.inHours.toString().padLeft(2, '0');
  final minutes = (elapsed.inMinutes % 60).toString().padLeft(2, '0');
  final seconds = (elapsed.inSeconds % 60).toString().padLeft(2, '0');
  final tenths = (elapsed.inMilliseconds ~/ 100) % 10;
  final fraction = exact
      ? (elapsed.inMilliseconds % 1000).toString().padLeft(3, '0')
      : tenths.toString();
  return '$hours:$minutes:$seconds.$fraction';
}
