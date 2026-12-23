import 'package:aarongonzales01/constants/app_constants.dart';
import 'package:aarongonzales01/helpers/di.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

/// Identifies this install to the server, so each phone appears once in
/// "Signed-in devices" under a readable name.
final class DeviceIdentity {
  DeviceIdentity._();

  static String _name = 'Unknown device';

  /// A random ID made on first launch and kept until the app is removed.
  static String get id {
    final stored = appData.read(kKeyDeviceID);
    if (stored is String && stored.isNotEmpty) return stored;
    final created = const Uuid().v4();
    appData.write(kKeyDeviceID, created);
    return created;
  }

  /// For example "Google Pixel 10a (Android 16)" or "iPhone 15 (iOS 26.1)".
  static String get name => _name;

  /// Reads the model name once at startup. Never throws.
  static Future<void> load() async {
    try {
      final info = DeviceInfoPlugin();
      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          final android = await info.androidInfo;
          _name = describeDevice(
            maker: android.manufacturer,
            model: android.model,
            system: 'Android ${android.version.release}',
          );
        case TargetPlatform.iOS:
          final ios = await info.iosInfo;
          _name = describeDevice(
            maker: '',
            model: ios.modelName.isNotEmpty ? ios.modelName : ios.model,
            system: 'iOS ${ios.systemVersion}',
          );
        default:
          break;
      }
    } catch (_) {
      // Keep the generic name.
    }
  }

  static Map<String, String> get headers => {
    'X-Device-Id': id,
    'X-Device-Name': name,
  };
}

/// Joins maker and model without repeating the maker ("Google Pixel 10a",
/// not "Google Google Pixel 10a"), then adds the system version.
@visibleForTesting
String describeDevice({
  required String maker,
  required String model,
  required String system,
}) {
  final cleanMaker = maker.trim();
  final cleanModel = model.trim();
  final withMaker =
      cleanMaker.isEmpty ||
          cleanModel.toLowerCase().startsWith(cleanMaker.toLowerCase())
      ? cleanModel
      : '${cleanMaker[0].toUpperCase()}${cleanMaker.substring(1)} $cleanModel';
  final device = withMaker.isEmpty ? 'Unknown device' : withMaker;
  return '$device ($system)';
}
