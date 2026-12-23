import 'package:aarongonzales01/features/devices/signed_in_device.dart';
import 'package:aarongonzales01/helpers/device_identity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 23, 12);

  test('names a device without repeating the maker', () {
    expect(
      describeDevice(maker: 'Google', model: 'Pixel 10a', system: 'Android 16'),
      'Google Pixel 10a (Android 16)',
    );
    expect(
      describeDevice(maker: 'samsung', model: 'SM-S921B', system: 'Android 15'),
      'Samsung SM-S921B (Android 15)',
    );
    expect(
      describeDevice(maker: 'Xiaomi', model: 'Xiaomi 14', system: 'Android 15'),
      'Xiaomi 14 (Android 15)',
    );
    expect(
      describeDevice(maker: '', model: 'iPhone 15', system: 'iOS 26.1'),
      'iPhone 15 (iOS 26.1)',
    );
    expect(
      describeDevice(maker: '', model: ' ', system: 'iOS 26.1'),
      'Unknown device (iOS 26.1)',
    );
  });

  test('lists this device first, then the most recently used', () {
    SignedInDevice device(int id, DateTime? at, {bool current = false}) =>
        SignedInDevice(
          id: id,
          name: '$id',
          lastActiveAt: at,
          isCurrent: current,
        );

    final sorted = SignedInDevice.sorted([
      device(1, DateTime(2026, 12, 1)),
      device(2, null),
      device(3, DateTime(2026, 12, 20), current: true),
      device(4, DateTime(2026, 12, 22)),
    ]);

    expect(sorted.map((d) => d.id), [3, 4, 1, 2]);
  });

  test('parses the server list', () {
    final device = SignedInDevice.fromJson({
      'id': '7',
      'name': 'Google Pixel 10a (Android 16)',
      'last_active_at': '2026-12-23T10:00:00+00:00',
      'is_current': true,
    });

    expect(device.id, 7);
    expect(device.isCurrent, isTrue);
    expect(device.lastActiveAt, isNotNull);
  });

  test('describes when a device was last active', () {
    expect(
      lastActiveLabel(now.subtract(const Duration(seconds: 5)), now),
      'Active just now',
    );
    expect(
      lastActiveLabel(now.subtract(const Duration(hours: 3)), now),
      'Active 3h ago',
    );
    expect(lastActiveLabel(DateTime(2026, 12, 22, 9), now), 'Active yesterday');
    expect(lastActiveLabel(DateTime(2026, 12, 20), now), 'Active 3 days ago');
    expect(lastActiveLabel(DateTime(2026, 11, 2), now), 'Last active Nov 2');
    expect(lastActiveLabel(null, now), 'Last active unknown');
  });
}
