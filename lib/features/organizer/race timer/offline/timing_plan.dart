import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'timing_session.dart';

class TimingPlan {
  const TimingPlan({
    required this.owner,
    required this.deviceId,
    required this.data,
    required this.clockOffsetMs,
    required this.calibratedAtMs,
  });

  final String owner;
  final String deviceId;
  final Map<String, dynamic> data;
  final int clockOffsetMs;
  final int calibratedAtMs;

  String get runKey => data['run_key'] as String;
  String get eventSlug => data['event_slug'] as String;
  String get eventTitle => data['event_title'] as String;
  bool get isLead => data['lead_device_id'] == deviceId;
  int get deviceCount => data['device_count'] as int;
  int get joinedDevices => data['joined_devices'] as int;
  int? get officialStartMs => data['started_at_ms'] as int?;
  List<TimingRunner> get runners => (data['roster'] as List)
      .cast<Map<String, dynamic>>()
      .map(TimingRunner.fromJson)
      .toList(growable: false);

  TimingSession open(String? input, {required int localNowMs}) {
    final age = localNowMs - calibratedAtMs;
    if (age < 0 || age > const Duration(days: 2).inMilliseconds) {
      throw const FormatException(
        'Reconnect and refresh this timing plan to check the clock.',
      );
    }
    final estimatedServerNow = localNowMs + clockOffsetMs;
    if (isLead && officialStartMs == null && joinedDevices != deviceCount) {
      throw const FormatException(
        'Refresh the plan after every timing phone has joined.',
      );
    }
    final start =
        officialStartMs ??
        (isLead ? estimatedServerNow : parseTimingCode(runKey, input ?? ''));
    if (start < (data['prepared_at_ms'] as int) - 5000 ||
        start > estimatedServerNow + 5000) {
      throw const FormatException(
        'Check this phone’s clock and the race start code.',
      );
    }
    return TimingSession(
      runKey: runKey,
      owner: owner,
      eventSlug: eventSlug,
      eventTitle: eventTitle,
      startedAtMs: start - clockOffsetMs,
      runners: runners,
      officialStartMs: start,
      leadDeviceId: data['lead_device_id'] as String,
      deviceId: deviceId,
      deviceCount: deviceCount,
    );
  }

  Map<String, Object?> toRow() => {
    'owner': owner,
    'event_slug': eventSlug,
    'run_key': runKey,
    'payload': jsonEncode(data),
    'device_id': deviceId,
    'clock_offset_ms': clockOffsetMs,
    'calibrated_at_ms': calibratedAtMs,
  };

  factory TimingPlan.fromRow(Map<String, Object?> row) => TimingPlan(
    owner: row['owner'] as String,
    deviceId: row['device_id'] as String,
    data: jsonDecode(row['payload'] as String) as Map<String, dynamic>,
    clockOffsetMs: row['clock_offset_ms'] as int,
    calibratedAtMs: row['calibrated_at_ms'] as int,
  );
}

String timingCode(String runKey, int startedAtMs) {
  final timestamp = startedAtMs.toRadixString(36).toUpperCase().padLeft(8, '0');
  final check = sha256
      .convert(utf8.encode('$runKey:$timestamp'))
      .toString()
      .substring(0, 5)
      .toUpperCase();
  return '${timestamp.substring(0, timestamp.length - 4)}-${timestamp.substring(timestamp.length - 4)}-$check';
}

int parseTimingCode(String runKey, String input) {
  final normalized = input.trim().toUpperCase();
  final parts = RegExp(
    r'^([0-9A-Z]{4,5})-?([0-9A-Z]{4})-?([0-9A-F]{5})$',
  ).firstMatch(normalized);
  if (parts != null) {
    final stamp = int.parse('${parts[1]}${parts[2]}', radix: 36);
    if (stamp > 1670000000000 &&
        timingCode(runKey, stamp) == '${parts[1]}-${parts[2]}-${parts[3]}') {
      return stamp;
    }
  }
  throw const FormatException(
    'Enter the start code from the lead phone for this race.',
  );
}
