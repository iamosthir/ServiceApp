import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/api/api_client.dart';
import 'core/auth/auth_state.dart';
import 'core/providers/app_settings_provider.dart';
import 'core/providers/connectivity_provider.dart';
import 'core/router/app_router.dart';
import 'core/services/push_notifications_service.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/websocket/realtime_provider.dart';
import 'core/websocket/realtime_service.dart';
import 'features/tracking/providers/professional_tracking_publisher.dart';
import 'l10n/l10n.dart';

class HirfliApp extends ConsumerWidget {
  const HirfliApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final router = ref.watch(appRouterProvider);

    return _SessionBootstrap(
      child: MaterialApp.router(
        title: 'HIRFLI',
        debugShowCheckedModeBanner: false,
        routerConfig: router,
        locale: settings.locale,
        supportedLocales: L10n.supported,
        localizationsDelegates: const <LocalizationsDelegate<Object>>[
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: AppTheme.light(settings.locale),
        darkTheme: AppTheme.dark(settings.locale),
        themeMode: settings.themeMode,
        builder: (context, child) => _AppOverlays(child: child!),
      ),
    );
  }
}

/// Mounted above [MaterialApp.router] so the session-scoped providers
/// (Pusher WebSocket session, professional GPS publisher) stay alive
/// for the whole app lifetime instead of being torn down whenever the
/// last screen that watches them pops. Renders nothing of its own.
class _SessionBootstrap extends ConsumerWidget {
  const _SessionBootstrap({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(realtimeSessionProvider);
    ref.watch(professionalTrackingControllerProvider);
    // Keeps the FCM event streams (onTokenRefresh / onMessage /
    // onMessageOpenedApp) alive for the whole session.
    ref.watch(pushNotificationsBridgeProvider);
    return child;
  }
}

/// Wraps the entire app to provide:
/// 1. Offline connectivity banner
/// 2. WebSocket connection-lost banner
/// 3. App lifecycle observer (resume/pause)
class _AppOverlays extends ConsumerStatefulWidget {
  const _AppOverlays({required this.child});

  final Widget child;

  @override
  ConsumerState<_AppOverlays> createState() => _AppOverlaysState();
}

class _AppOverlaysState extends ConsumerState<_AppOverlays>
    with WidgetsBindingObserver {
  bool _wasOffline = false;

  /// Backgrounding-disconnect grace timer. The user often switches apps
  /// briefly (Maps for an address, Camera for a chat photo) — tearing
  /// the socket down on every `paused` would churn Pusher concurrent-
  /// connection slots and burn battery on the reconnect handshake. We
  /// only disconnect after the app stays paused for ~30 s.
  Timer? _backgroundDisconnectTimer;
  static const Duration _backgroundGrace = Duration(seconds: 30);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _backgroundDisconnectTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _onAppResumed();
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
        _onAppPaused();
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        break;
    }
  }

  void _onAppResumed() {
    _backgroundDisconnectTimer?.cancel();
    _backgroundDisconnectTimer = null;
    _reconnectWebSocketIfNeeded();
  }

  void _reconnectWebSocketIfNeeded() {
    final token = ref.read(authStateProvider).token;
    if (token == null || token.isEmpty) return;
    final service = ref.read(realtimeServiceProvider);
    if (!service.isConnected) {
      service.connect(bearerToken: token);
    }
  }

  void _onAppPaused() {
    // GPS publishing pauses itself via the tracking controller's
    // stream subscription; no explicit action needed here.
    // For the WebSocket: arm the grace timer. If the user comes back
    // before it fires, [_onAppResumed] cancels it.
    _backgroundDisconnectTimer?.cancel();
    _backgroundDisconnectTimer = Timer(_backgroundGrace, () {
      ref.read(realtimeServiceProvider).disconnect();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = ref.watch(isOnlineProvider);
    final realtimeState = ref.watch(realtimeConnectionStateProvider);
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Show "Session expired" snackbar when a 401 forced logout.
    ref.listen<bool>(sessionExpiredFlagProvider, (_, showExpired) {
      if (!showExpired || !mounted) return;
      ref.read(sessionExpiredFlagProvider.notifier).state = false;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(
          content: Text(l10n.sessionExpired),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 4),
          behavior: SnackBarBehavior.floating,
        ));
    });

    // Show "back online" snackbar when recovering from offline, and
    // reconnect WebSocket since it likely dropped during the outage.
    if (_wasOffline && isOnline) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(
            content: Text(l10n.connectivityBack),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ));
        _reconnectWebSocketIfNeeded();
      });
    }
    _wasOffline = !isOnline;

    return Column(
      children: [
        // ── Offline banner ──────────────────────────────────────────
        if (!isOnline)
          MaterialBanner(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            backgroundColor: isDark
                ? const Color(0xFF2A1A1A)
                : AppColors.error.withValues(alpha: 0.08),
            leading: Icon(
              Icons.wifi_off_rounded,
              color: isDark ? AppColors.error : AppColors.error,
              size: 20,
            ),
            content: Text(
              l10n.connectivityOffline,
              style: TextStyle(
                color: isDark ? AppColors.dTextPrimary : AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            actions: const [SizedBox.shrink()],
          ),

        // ── WebSocket connection-lost banner ────────────────────────
        if (isOnline && realtimeState == RealtimeConnectionState.failed)
          MaterialBanner(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            backgroundColor: isDark
                ? const Color(0xFF2A2514)
                : AppColors.warning.withValues(alpha: 0.08),
            leading: Icon(
              Icons.sync_problem_rounded,
              color: AppColors.warning,
              size: 20,
            ),
            content: Text(
              l10n.connectionFailed,
              style: TextStyle(
                color: isDark ? AppColors.dTextPrimary : AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            actions: [
              TextButton(
                onPressed: _reconnectWebSocketIfNeeded,
                child: Text(l10n.commonRetry),
              ),
            ],
          ),

        // ── App content ─────────────────────────────────────────────
        Expanded(child: widget.child),
      ],
    );
  }
}
