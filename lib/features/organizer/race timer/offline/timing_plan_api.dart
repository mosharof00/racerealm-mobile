import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:dio/dio.dart';

import 'timing_journal.dart';
import 'timing_plan.dart';

Future<TimingPlan> downloadTimingPlan(
  String owner,
  String slug, {
  int? deviceCount,
  List<int> attendeeIds = const [],
}) async {
  final journal = TimingJournal.instance;
  final device = await journal.deviceId();
  if (currentTimingOwner() != owner) {
    throw StateError('Organizer session changed.');
  }
  final before = DateTime.now().millisecondsSinceEpoch;
  final stopwatch = Stopwatch()..start();
  final response = await DioSingleton.instance.dio.post<Map<String, dynamic>>(
    '/v1/events/$slug/race/timing-plan',
    data: {
      'device_id': device,
      if (deviceCount != null) ...{
        'device_count': deviceCount,
        'attendee_ids': attendeeIds,
      },
    },
    options: Options(
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 8),
    ),
  );
  final after = DateTime.now().millisecondsSinceEpoch;
  if (currentTimingOwner() != owner) {
    throw StateError('Organizer session changed.');
  }
  final data = response.data?['data'] as Map<String, dynamic>;
  final serverTime = data['server_time_ms'] as int;
  if ((after - before - stopwatch.elapsedMilliseconds).abs() > 500) {
    throw const FormatException(
      'The phone clock changed. Refresh the timing plan.',
    );
  }
  final plan = TimingPlan(
    owner: owner,
    deviceId: device,
    data: data,
    clockOffsetMs: serverTime - before - stopwatch.elapsedMilliseconds ~/ 2,
    calibratedAtMs: after,
  );
  await journal.savePlan(plan);
  return plan;
}

String timingRequestMessage(Object error, String fallback) {
  if (error is FormatException) return error.message;
  if (error is DioException) {
    final body = error.response?.data;
    if (body is Map && body['message'] is String) {
      return body['message'] as String;
    }
  }
  return fallback;
}
