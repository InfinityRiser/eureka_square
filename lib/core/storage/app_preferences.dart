import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'app_preferences.g.dart';

/// Preference keys
abstract class PrefKeys {
  static const String themeMode = 'theme_mode';
  static const String locale = 'locale';
  static const String onboardingComplete = 'onboarding_complete';
  static const String notificationsEnabled = 'notifications_enabled';
  static const String analyticsEnabled = 'analytics_enabled';
  static const String lastSyncTime = 'last_sync_time';
  static const String appOpenCount = 'app_open_count';
  static const String firstLaunchDate = 'first_launch_date';
}

/// App preferences service for non-sensitive settings
class AppPreferences {
  final SharedPreferences _prefs;

  AppPreferences(this._prefs);

  // Theme Mode
  ThemeMode get themeMode {
    final value = _prefs.getString(PrefKeys.themeMode);
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(PrefKeys.themeMode, mode.name);
  }

  // Locale
  Locale? get locale {
    final value = _prefs.getString(PrefKeys.locale);
    if (value == null) return null;
    final parts = value.split('_');
    return Locale(parts[0], parts.length > 1 ? parts[1] : null);
  }

  Future<void> setLocale(Locale locale) async {
    final value = locale.countryCode != null
        ? '${locale.languageCode}_${locale.countryCode}'
        : locale.languageCode;
    await _prefs.setString(PrefKeys.locale, value);
  }

  // Onboarding
  bool get isOnboardingComplete {
    return _prefs.getBool(PrefKeys.onboardingComplete) ?? false;
  }

  Future<void> setOnboardingComplete(bool value) async {
    await _prefs.setBool(PrefKeys.onboardingComplete, value);
  }

  // Notifications
  bool get notificationsEnabled {
    return _prefs.getBool(PrefKeys.notificationsEnabled) ?? true;
  }

  Future<void> setNotificationsEnabled(bool value) async {
    await _prefs.setBool(PrefKeys.notificationsEnabled, value);
  }

  // Analytics
  bool get analyticsEnabled {
    return _prefs.getBool(PrefKeys.analyticsEnabled) ?? true;
  }

  Future<void> setAnalyticsEnabled(bool value) async {
    await _prefs.setBool(PrefKeys.analyticsEnabled, value);
  }

  // Last Sync Time
  DateTime? get lastSyncTime {
    final value = _prefs.getInt(PrefKeys.lastSyncTime);
    return value != null ? DateTime.fromMillisecondsSinceEpoch(value) : null;
  }

  Future<void> setLastSyncTime(DateTime time) async {
    await _prefs.setInt(PrefKeys.lastSyncTime, time.millisecondsSinceEpoch);
  }

  // App Open Count
  int get appOpenCount {
    return _prefs.getInt(PrefKeys.appOpenCount) ?? 0;
  }

  Future<void> incrementAppOpenCount() async {
    await _prefs.setInt(PrefKeys.appOpenCount, appOpenCount + 1);
  }

  // First Launch Date
  DateTime? get firstLaunchDate {
    final value = _prefs.getInt(PrefKeys.firstLaunchDate);
    return value != null ? DateTime.fromMillisecondsSinceEpoch(value) : null;
  }

  Future<void> setFirstLaunchDate() async {
    if (firstLaunchDate == null) {
      await _prefs.setInt(
        PrefKeys.firstLaunchDate,
        DateTime.now().millisecondsSinceEpoch,
      );
    }
  }

  // Clear all preferences
  Future<void> clear() async {
    await _prefs.clear();
  }
}

/// Provider for SharedPreferences instance
@Riverpod(keepAlive: true)
Future<SharedPreferences> sharedPreferences(Ref ref) async {
  return await SharedPreferences.getInstance();
}

/// Provider for AppPreferences
@Riverpod(keepAlive: true)
Future<AppPreferences> appPreferences(Ref ref) async {
  final prefs = await ref.watch(sharedPreferencesProvider.future);
  return AppPreferences(prefs);
}
