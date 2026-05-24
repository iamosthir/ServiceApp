import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/services/push_notifications_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ]);

  // Bring up Firebase + FCM before `runApp` so the background handler
  // and token stream are ready by the time the first widget builds.
  // Fails soft when `google-services.json` / `GoogleService-Info.plist`
  // is missing — the rest of the app still runs.
  await initializePushNotifications();

  runApp(
    const ProviderScope(child: HirfliApp()),
  );
}
