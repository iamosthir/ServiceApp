import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_app/core/config/api_config.dart';
import 'package:service_app/core/websocket/realtime_service.dart';
import 'package:service_app/features/tracking/data/models/tracking_models.dart';

/// MethodChannel that pusher_channels_flutter v2.x uses to talk to the
/// native Pusher SDK. Mirrored verbatim — keep in sync with the upstream
/// plugin if it changes.
const MethodChannel _pusherChannel = MethodChannel('pusher_channels_flutter');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<MethodCall> calls;

  setUp(() {
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_pusherChannel, (call) async {
      calls.add(call);
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_pusherChannel, null);
  });

  test('connect() forwards apiKey + cluster to plugin init', () async {
    final service = RealtimeService(dio: Dio());

    await service.connect(bearerToken: 'sanctum-token');

    final init = calls.firstWhere((c) => c.method == 'init');
    final args = (init.arguments as Map).cast<String, dynamic>();
    expect(args['apiKey'], ApiConfig.pusherAppKey);
    expect(args['cluster'], ApiConfig.pusherAppCluster);
    // Authorizer flag must be set so the plugin calls back into Dart for
    // private-channel auth instead of trying to POST itself.
    expect(args['authorizer'], isTrue);
    expect(calls.any((c) => c.method == 'connect'), isTrue);
  });

  test('subscribeToServiceRequest() asks for private-service-request.{uuid}',
      () async {
    final service = RealtimeService(dio: Dio());
    await service.connect(bearerToken: 'sanctum-token');
    calls.clear();

    final sub = service.subscribeToServiceRequest('uuid-123').listen((_) {});
    // Subscribe is async — let the microtask run.
    await Future<void>.delayed(Duration.zero);

    final subscribeCall = calls.firstWhere((c) => c.method == 'subscribe');
    final args = (subscribeCall.arguments as Map).cast<String, dynamic>();
    expect(args['channelName'], 'private-service-request.uuid-123');

    await sub.cancel();
  });

  test(
    'professional.location-updated event yields a parsed LocationUpdate',
    () async {
      final service = RealtimeService(dio: Dio());
      await service.connect(bearerToken: 'sanctum-token');

      final completer = Completer<LocationUpdate>();
      final sub = service.subscribeToServiceRequest('uuid-123').listen((u) {
        if (!completer.isCompleted) completer.complete(u);
      });
      await Future<void>.delayed(Duration.zero);

      // Pusher delivers the data field as a JSON-encoded string on the
      // wire — match the native plugin's behaviour exactly.
      final eventArgs = <String, Object?>{
        'channelName': 'private-service-request.uuid-123',
        'eventName': 'professional.location-updated',
        'userId': '',
        'data': jsonEncode(<String, Object?>{
          'request_uuid': 'uuid-123',
          'lat': 33.3152,
          'lng': 44.3661,
          'heading': 87.4,
          'speed': 12.3,
          'eta_minutes': 4,
          'distance_km': 1.2,
          'timestamp': '2026-04-27T13:05:11+00:00',
        }),
      };

      await TestDefaultBinaryMessengerBinding
          .instance.defaultBinaryMessenger
          .handlePlatformMessage(
        _pusherChannel.name,
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('onEvent', eventArgs),
        ),
        (_) {},
      );

      final got = await completer.future.timeout(const Duration(seconds: 1));
      expect(got.latitude, closeTo(33.3152, 1e-9));
      expect(got.longitude, closeTo(44.3661, 1e-9));
      expect(got.etaMinutes, 4);
      expect(got.distanceKm, closeTo(1.2, 1e-9));

      await sub.cancel();
    },
  );
}
