import 'dart:async';

import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'timing_journal.dart';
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
  Future<void>? _sync;
  Timer? _retry;
  Timer? _refresh;
  int _writes = 0;

  int get pending => captures.where((item) => item.pending).length;
  int get elapsedMs => clock?.elapsedMs ?? 0;
  bool get canRecord => clock != null && !ending && !ended;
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
        if (pending > 0 && !ending) unawaited(sync());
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
    if (ending || currentTimingOwner() != session.owner) return;
    await _save(() => _journal.assign(session, operationId, runnerId));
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
      for (final item in captures.where((item) => item.pending)) {
        try {
          if (!item.synced) await _sendCapture(item);
          if (item.needsAssignment) await _sendAssignment(item);
        } on DioException catch (error) {
          final status = error.response?.statusCode;
          if (status == 409 || status == 422 || status == 404) {
            feedback =
                'A finish needs review. It is still saved on this phone.';
            continue;
          }
          rethrow;
        }
      }
    } on DioException catch (error) {
      if (_disposed) return;
      final status = error.response?.statusCode;
      feedback = status == 401 || status == 403
          ? 'Organizer access is required to sync.'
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

  Future<void> _sendCapture(TimingCapture item) async {
    final response = await _dio.post<Map<String, dynamic>>(
      _endpoint,
      data: {
        'run_key': session.runKey,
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
    await _journal.markSynced(item.operationId);
  }

  Future<void> _sendAssignment(TimingCapture item) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '$_endpoint/${item.operationId}',
      data: {'run_key': session.runKey, 'attendee_id': item.attendeeId},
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
    if (!_canWrite || _writes > 0) return;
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
      final finishedAtMs = session.startedAtMs + elapsedMs;
      final response = await _dio.post<Map<String, dynamic>>(
        Endpoints.stopRace(session.eventSlug),
        data: {'run_key': session.runKey},
        options: _timeouts,
        cancelToken: _requests,
      );
      _data(response);
      await _journal.closeSession(session.runKey, finishedAtMs);
      clock?.stop();
      ended = true;
    } catch (_) {
      localMessage =
          'Could not confirm the race ended. Reconnect and try again.';
    } finally {
      ending = false;
      _notify();
    }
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
