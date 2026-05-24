import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  final Locale locale;
  final ThemeMode themeMode;
  final bool onboardingSeen;
  final bool hydrated;

  const AppSettings({
    required this.locale,
    required this.themeMode,
    required this.onboardingSeen,
    required this.hydrated,
  });

  bool get isArabic => locale.languageCode == 'ar';
  bool get isDark => themeMode == ThemeMode.dark;

  AppSettings copyWith({
    Locale? locale,
    ThemeMode? themeMode,
    bool? onboardingSeen,
    bool? hydrated,
  }) {
    return AppSettings(
      locale: locale ?? this.locale,
      themeMode: themeMode ?? this.themeMode,
      onboardingSeen: onboardingSeen ?? this.onboardingSeen,
      hydrated: hydrated ?? this.hydrated,
    );
  }
}

class AppSettingsNotifier extends StateNotifier<AppSettings> {
  AppSettingsNotifier()
      : super(const AppSettings(
          locale: Locale('en'),
          themeMode: ThemeMode.light,
          onboardingSeen: false,
          hydrated: false,
        )) {
    _load();
  }

  static const String _kLocaleKey = 'app.locale';
  static const String _kThemeKey = 'app.themeMode';
  static const String _kOnboardingSeenKey = 'app.onboardingSeen';

  static const String _localeEn = 'en';
  static const String _localeAr = 'ar';
  static const String _themeLight = 'light';
  static const String _themeDark = 'dark';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final storedLocale = prefs.getString(_kLocaleKey) ?? _localeEn;
    final storedTheme = prefs.getString(_kThemeKey) ?? _themeLight;
    final storedSeen = prefs.getBool(_kOnboardingSeenKey) ?? false;

    state = AppSettings(
      locale: Locale(storedLocale == _localeAr ? _localeAr : _localeEn),
      themeMode:
          storedTheme == _themeDark ? ThemeMode.dark : ThemeMode.light,
      onboardingSeen: storedSeen,
      hydrated: true,
    );
  }

  Future<void> toggleLocale() async {
    final next = state.isArabic ? const Locale(_localeEn) : const Locale(_localeAr);
    await setLocale(next);
  }

  Future<void> setLocale(Locale locale) async {
    state = state.copyWith(locale: locale);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLocaleKey, locale.languageCode);
  }

  Future<void> toggleTheme() async {
    final next = state.isDark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kThemeKey,
      mode == ThemeMode.dark ? _themeDark : _themeLight,
    );
  }

  Future<void> markOnboardingSeen() async {
    if (state.onboardingSeen) return;
    state = state.copyWith(onboardingSeen: true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboardingSeenKey, true);
  }
}

final appSettingsProvider =
    StateNotifierProvider<AppSettingsNotifier, AppSettings>(
  (ref) => AppSettingsNotifier(),
);
