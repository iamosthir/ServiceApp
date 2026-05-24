import 'dart:io' show Platform;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:uuid/uuid.dart';

/// Generates and persists a stable per-install UUID that the backend
/// uses to index device-token rows. Must be generated exactly once per
/// fresh install and then kept forever — re-generating would orphan the
/// backend row and break pushes until the user logs in again.
///
/// A new UUID on reinstall is intentional; the backend purges the
/// previous row when FCM marks its token invalid.
class DeviceIdService {
  DeviceIdService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _key = 'hirfli.device_id';

  final FlutterSecureStorage _storage;
  String? _cached;

  Future<String> getOrCreate() async {
    final cached = _cached;
    if (cached != null) return cached;

    final stored = await _storage.read(key: _key);
    if (stored != null && stored.isNotEmpty) {
      _cached = stored;
      return stored;
    }

    final generated = const Uuid().v4();
    await _storage.write(key: _key, value: generated);
    _cached = generated;
    return generated;
  }
}

/// Normalised platform string expected by the backend contract.
/// Returns one of `'android'`, `'ios'`, `'web'`, `'other'`.
String currentPlatformName() {
  if (kIsWeb) return 'web';
  if (Platform.isAndroid) return 'android';
  if (Platform.isIOS) return 'ios';
  return 'other';
}

/// Best-effort human-readable label for the `device_name` field on
/// `POST /auth/login` — used by the backend to title the Sanctum token
/// (e.g. "Pixel 8", "iPhone 15 Pro").
Future<String> readDeviceLabel({DeviceInfoPlugin? plugin}) async {
  final info = plugin ?? DeviceInfoPlugin();
  try {
    if (kIsWeb) return 'Web browser';
    if (Platform.isAndroid) {
      final android = await info.androidInfo;
      final model = android.model;
      if (model.isNotEmpty) return model;
      return 'Android device';
    }
    if (Platform.isIOS) {
      final ios = await info.iosInfo;
      final name = ios.utsname.machine;
      if (name.isNotEmpty) return name;
      return ios.name.isNotEmpty ? ios.name : 'iOS device';
    }
  } catch (_) {
    // Fall through to generic fallbacks below.
  }
  if (Platform.isMacOS) return 'macOS device';
  if (Platform.isWindows) return 'Windows device';
  if (Platform.isLinux) return 'Linux device';
  return 'Hirfli mobile';
}

/// Semantic app version (e.g. `"1.2.3"`) from the platform bundle.
/// Empty string when the platform doesn't expose one.
Future<String> readAppVersion({PackageInfo? packageInfo}) async {
  try {
    final info = packageInfo ?? await PackageInfo.fromPlatform();
    return info.version;
  } catch (_) {
    return '';
  }
}

final deviceIdServiceProvider = Provider<DeviceIdService>(
  (ref) => DeviceIdService(),
);
