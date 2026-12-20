import 'dart:async';

import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'timing_journal.dart';
import 'timing_plan_api.dart';
import 'timing_session.dart';

class TimingController extends ChangeNotifier {
  TimingController(this.session);

  final TimingSession session;
  final _journal = TimingJournal.instance;
  final _requests = CancelToken();
  final _timeouts = Options(
    connectTimeout: const Duration(seconds: 5),
    sendTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 10),
  );
  List<TimingCapture> captures = const [];
  List<int> queue = const [];
  TimingClock? clock;
  String? syncMessage;
  String? localMessage;
  bool _disposed = false;
  bool ending = false;
  bool ended = false;
  bool resultsReviewAvailable = false;
  bool startConfirmed = false;
  int? stopRequestedAtMs;
  int? otherPhonesReady;
  final assignmentConflicts = <String>{};
  Future<void>? _sync;
  Timer? _retry;
  Timer? _refresh;
  int _writes = 0;

  int get pending => captures.where((item) => item.pending).length;
  int get elapsedMs => clock?.elapsedMs ?? 0;
  bool get canRecord =>
      clock != null && !ending && !ended && stopRequestedAtMs == null;
  bool get canAssign => !ending && (stopRequestedAtMs == null || ended);
  bool get needsSync =>
      pending > 0 ||
      (session.prepared && !startConfirmed) ||
      (stopRequestedAtMs != null && !ended);
  int get duplicates =>
      captures.where((item) => item.officialElapsedMs != null).length;
  Map<String, dynamic> get _run => {
    'run_key': session.runKey,
    if (session.deviceId != null) 'device_id': session.deviceId,
  };
  String get _race => '/v1/events/${session.eventSlug}/race';
  bool get _canWrite => canRecord && currentTimingOwner() == session.owner;

  String get _endpoint =>
      '/v1/events/${session.eventSlug}/race/finish-captures';
  Dio get _dio {
    if (_disposed || currentTimingOwner() != session.owner) {
      throw StateError('Sign in as the organizer who started this race.');
    }
    return DioSingleton.instance.dio;
  }

  Future<void> open() async {
    try {
      await _reload();
      if (_disposed) return;
      ended = session.endedAtMs != null;
      stopRequestedAtMs = session.stopRequestedAtMs;
      clock = TimingClock(
        session,
        lastCaptureMs: captures.fold(0, (max, item) {
          return item.elapsedMs > max ? item.elapsedMs : max;
        }),
      );
      localMessage = null;
      _refresh ??= Timer.periodic(const Duration(milliseconds: 100), (_) {
        if (canRecord) _notify();
      });
      _retry ??= Timer.periodic(const Duration(seconds: 5), (_) {
        if ((needsSync ||
                (session.prepared && !session.isFollower && !ended)) &&
            !ending) {
          unawaited(sync());
        }
      });
      _notify();
      unawaited(sync());
    } catch (_) {
      localMessage = 'Could not open the saved race. Try again.';
      _notify();
    }
  }

  Future<void> record(int? runnerId) async {
    if (!_canWrite) return;
    final elapsed = elapsedMs;
    await _save(() => _journal.capture(session, elapsed, runnerId));
  }

  Future<bool> submitBib(String bib, {required bool finish}) async {
    if (!_canWrite) return false;
    final elapsed = elapsedMs;
    final matches = session.runners.where((runner) => runner.bib == bib);
    final runner = bib.isNotEmpty && matches.length == 1
        ? matches.single
        : null;
    if (runner == null) {
      localMessage = matches.length > 1
          ? 'More than one runner has this bib. Choose the runner from the grid.'
          : 'This bib is not on the start list.';
      _notify();
      return false;
    }
    if (captures.any((capture) => capture.attendeeId == runner.id)) {
      localMessage = 'This runner already has a finish.';
      _notify();
      return false;
    }
    if (!finish && queue.contains(runner.id)) {
      localMessage = 'This runner is already queued.';
      _notify();
      return false;
    }
    return _save(
      () => finish
          ? _journal.capture(session, elapsed, runner.id)
          : _journal.enqueue(session, runner.id),
    );
  }

  Future<void> recordQueued({required bool all}) async {
    if (!_canWrite || queue.isEmpty) return;
    final elapsed = elapsedMs;
    await _save(() => _journal.captureQueued(session, elapsed, all: all));
  }

  Future<void> removeQueued(int runnerId) async {
    if (!_canWrite) return;
    await _save(() => _journal.dequeue(session.runKey, runnerId));
  }

  Future<void> assign(String operationId, int runnerId) async {
    if (!canAssign || currentTimingOwner() != session.owner) {
      return;
    }
    await _save(() => _journal.assign(session, operationId, runnerId));
  }

  Future<void> clearAssignment(String operationId) async {
    if (!canAssign ||
        _sync != null ||
        currentTimingOwner() != session.owner ||
        !assignmentConflicts.remove(operationId)) {
      return;
    }
    await _save(
      () => _journal.clearPendingAssignment(session.runKey, operationId),
    );
  }

  Future<void> finishStation() async {
    if (!session.isFollower || !_canWrite || _writes > 0) return;
    if (queue.isNotEmpty) {
      localMessage = 'Record or remove queued bibs before finishing timing.';
      _notify();
      return;
    }

    ending = true;
    try {
      await _requestStop();
      localMessage = null;
    } catch (_) {
      localMessage = 'Could not save that this phone finished timing.';
    } finally {
      ending = false;
      _notify();
    }
    await sync();
  }

  Future<void> _requestStop() async {
    final elapsed = elapsedMs;
    final atMs = session.startedAtMs + elapsed;
    await _journal.requestStop(session, atMs);
    stopRequestedAtMs = atMs;
    clock?.stopAt(elapsed);
  }

  Future<bool> _save(Future<void> Function() operation) async {
    ++_writes;
    try {
      await operation();
      localMessage = null;
      await _reload();
      unawaited(sync());
      return true;
    } catch (_) {
      localMessage =
          'Could not save that change. Check the finish list and try again.';
      return false;
    } finally {
      --_writes;
      _notify();
    }
  }

  Future<void> _reload() async {
    captures = await _journal.captures(session.runKey);
    queue = await _journal.queuedRunners(session.runKey);
  }

  Future<void> sync() {
    if (_disposed) return Future.value();
    return _sync ??= _sendPending().whenComplete(() {
      _sync = null;
      _notify();
    });
  }

  Future<void> _sendPending() async {
    String? feedback;
    try {
      await _reload();
      if (session.prepared) await _confirmStart();
      for (final item in captures.where((item) => item.pending)) {
        try {
          if (!item.synced) await _sendCapture(item);
          if (item.needsAssignment) {
            await _sendAssignment(item);
            assignmentConflicts.remove(item.operationId);
          }
        } on DioException catch (error) {
          final status = error.response?.statusCode;
          if (status == 409 || status == 422 || status == 404) {
            if (item.needsAssignment && status == 409) {
              assignmentConflicts.add(item.operationId);
            }
            feedback = timingRequestMessage(
              error,
              'A finish needs review. It is still saved on this phone.',
            );
            continue;
          }
          rethrow;
        }
      }
      if (stopRequestedAtMs case final atMs? when !ended && _writes == 0) {
        await _reload();
        if (pending == 0) await _confirmStop(atMs);
      }
    } on DioException catch (error) {
      if (_disposed) return;
      final status = error.response?.statusCode;
      feedback = status == 401 || status == 403
          ? 'Organizer access is required to sync.'
          : status == 409 || status == 422
          ? timingRequestMessage(
              error,
              'Review the timing plan before syncing.',
            )
          : 'Waiting for a connection. Finishes are saved on this phone.';
    } catch (_) {
      feedback = 'Sync could not finish. Saved finishes will be retried.';
    } finally {
      syncMessage = feedback;
      try {
        await _reload();
      } catch (_) {
        localMessage = 'Could not reload saved finishes.';
      }
    }
  }

  Future<void> _confirmStart() async {
    if (startConfirmed &&
        (session.isFollower || session.deviceCount == 1 || ended)) {
      return;
    }
    final response = await _dio.post<Map<String, dynamic>>(
      '$_race/timing-start',
      data: {..._run, 'started_at_ms': session.officialStartMs},
      options: _timeouts,
      cancelToken: _requests,
    );
    final result = _data(response);
    if (result['run_key'] != session.runKey ||
        result['started_at_ms'] != session.officialStartMs) {
      throw StateError('The server did not confirm this race start.');
    }
    startConfirmed = true;
    otherPhonesReady = result['ready_devices'] as int;
  }

  Future<void> _confirmStop(int atMs) async {
    final response = await _dio.post<Map<String, dynamic>>(
      session.isFollower
          ? '$_race/timing-ready'
          : Endpoints.stopRace(session.eventSlug),
      data: _run,
      options: _timeouts,
      cancelToken: _requests,
    );
    final result = _data(response);
    if (session.isFollower && result['run_key'] != session.runKey) {
      throw StateError('The server did not confirm this timing phone.');
    }
    await _journal.closeSession(session, atMs);
    resultsReviewAvailable = result['results_review_available'] == true;
    ended = true;
  }

  Future<void> _sendCapture(TimingCapture item) async {
    final response = await _dio.post<Map<String, dynamic>>(
      _endpoint,
      data: {
        ..._run,
        'captures': [
          {
            'operation_id': item.operationId,
            'elapsed_ms': item.elapsedMs,
            'attendee_id': item.originalAttendeeId,
          },
        ],
      },
      options: _timeouts,
      cancelToken: _requests,
    );
    final result = _data(response)['captures'] as List<dynamic>;
    final receipt = result.single as Map<String, dynamic>;
    _verifyReceipt(receipt, item);
    final attendee = receipt['attendee_id'];
    if (attendee != item.originalAttendeeId && attendee != item.attendeeId) {
      throw StateError('The server associated the finish with another runner.');
    }
    await _journal.markSynced(
      item.operationId,
      officialElapsedMs: receipt['official_elapsed_ms'] as int?,
    );
  }

  Future<void> _sendAssignment(TimingCapture item) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '$_endpoint/${item.operationId}',
      data: {..._run, 'attendee_id': item.attendeeId},
      options: _timeouts,
      cancelToken: _requests,
    );
    final receipt = _data(response);
    _verifyReceipt(receipt, item);
    if (receipt['attendee_id'] != item.attendeeId) {
      throw StateError('The server did not confirm the assignment.');
    }
    await _journal.markSynced(item.operationId, assignment: true);
  }

  Map<String, dynamic> _data(Response<Map<String, dynamic>> response) {
    final body = response.data;
    if (body?['success'] != true) {
      throw StateError('The server did not accept the timing operation.');
    }
    return body!['data'] as Map<String, dynamic>;
  }

  void _verifyReceipt(Map<String, dynamic> receipt, TimingCapture item) {
    if (receipt['operation_id'] != item.operationId ||
        receipt['elapsed_ms'] != item.elapsedMs) {
      throw StateError('The server returned a different timing operation.');
    }
  }

  Future<void> end() async {
    if (session.isFollower || !_canWrite || _writes > 0) return;
    ending = true;
    localMessage = null;
    _notify();
    try {
      await sync();
      if (pending > 0) {
        localMessage = 'Sync all saved finishes before ending the race.';
        return;
      }
      if (queue.isNotEmpty) {
        localMessage = 'Record or remove queued bibs before ending the race.';
        return;
      }
      if (session.prepared && !startConfirmed) {
        localMessage =
            syncMessage ?? 'Sync the race start before ending the race.';
        return;
      }
      if (session.prepared && otherPhonesReady != session.deviceCount! - 1) {
        localMessage =
            'Wait for every other timing phone to sync and finish timing.';
        return;
      }
      await _requestStop();
    } catch (_) {
      localMessage = 'Could not save that the race ended. Try again.';
    } finally {
      ending = false;
      _notify();
    }
    await sync();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _refresh?.cancel();
    _retry?.cancel();
    _requests.cancel();
    super.dispose();
  }
}
