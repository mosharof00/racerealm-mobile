import 'package:aarongonzales01/features/notifications/data/app_notification.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';

/// A phone or browser signed in to the current account.
final class SignedInDevice {
  const SignedInDevice({
    required this.id,
    required this.name,
    required this.lastActiveAt,
    required this.isCurrent,
  });

  final int id;
  final String name;
  final DateTime? lastActiveAt;
  final bool isCurrent;

  factory SignedInDevice.fromJson(Map<String, dynamic> json) => SignedInDevice(
    id: json['id'] is int ? json['id'] as int : int.parse('${json['id']}'),
    name: json['name']?.toString() ?? 'Unknown device',
    lastActiveAt: DateTime.tryParse(
      json['last_active_at']?.toString() ?? '',
    )?.toLocal(),
    isCurrent: json['is_current'] == true,
  );

  /// The current device first, then the most recently used.
  static List<SignedInDevice> sorted(List<SignedInDevice> devices) =>
      [...devices]..sort((a, b) {
        if (a.isCurrent != b.isCurrent) return a.isCurrent ? -1 : 1;
        final aTime = a.lastActiveAt ?? DateTime(0);
        final bTime = b.lastActiveAt ?? DateTime(0);
        return bTime.compareTo(aTime);
      });
}

/// "Active just now", "Active 3h ago", "Active yesterday", "Last active Nov 2".
String lastActiveLabel(DateTime? lastActiveAt, DateTime now) {
  final age = notificationAge(lastActiveAt, now);
  if (age.isEmpty) return 'Last active unknown';
  if (age == 'Just now' || age == 'Yesterday')
    return 'Active ${age.toLowerCase()}';
  if (age.endsWith('ago')) return 'Active $age';
  return 'Last active $age';
}

final class DevicesApi {
  DevicesApi._();
  static final DevicesApi instance = DevicesApi._();

  Future<List<SignedInDevice>> list() async {
    final response = await getHttp(Endpoints.signedInDevices());
    final body = response.data;
    final data = body is Map ? body['data'] : null;
    final rows = data is Map ? data['devices'] : null;
    return SignedInDevice.sorted([
      if (rows is List)
        for (final row in rows.whereType<Map>())
          SignedInDevice.fromJson(Map<String, dynamic>.from(row)),
    ]);
  }

  Future<void> signOut(int id) => deleteHttp(Endpoints.signOutDevice(id));

  Future<void> signOutAll() => postHttp(Endpoints.signOutAllDevices(), {});
}
