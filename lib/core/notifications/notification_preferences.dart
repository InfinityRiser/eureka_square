import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'notification_preferences.g.dart';

/// Keys for notification preferences
abstract class NotificationPrefsKeys {
  static const String pushEnabled = 'notification_push_enabled';
  static const String promotionalEnabled = 'notification_promotional_enabled';
  static const String transactionalEnabled = 'notification_transactional_enabled';
  static const String soundEnabled = 'notification_sound_enabled';
  static const String vibrationEnabled = 'notification_vibration_enabled';
  static const String badgeEnabled = 'notification_badge_enabled';
  static const String quietHoursEnabled = 'notification_quiet_hours_enabled';
  static const String quietHoursStart = 'notification_quiet_hours_start';
  static const String quietHoursEnd = 'notification_quiet_hours_end';
}

/// Notification preferences manager
class NotificationPreferences {
  final SharedPreferences _prefs;

  NotificationPreferences(this._prefs);

  // Push notifications
  bool get pushEnabled => _prefs.getBool(NotificationPrefsKeys.pushEnabled) ?? true;
  Future<void> setPushEnabled(bool value) async {
    await _prefs.setBool(NotificationPrefsKeys.pushEnabled, value);
  }

  // Promotional notifications
  bool get promotionalEnabled =>
      _prefs.getBool(NotificationPrefsKeys.promotionalEnabled) ?? true;
  Future<void> setPromotionalEnabled(bool value) async {
    await _prefs.setBool(NotificationPrefsKeys.promotionalEnabled, value);
  }

  // Transactional notifications
  bool get transactionalEnabled =>
      _prefs.getBool(NotificationPrefsKeys.transactionalEnabled) ?? true;
  Future<void> setTransactionalEnabled(bool value) async {
    await _prefs.setBool(NotificationPrefsKeys.transactionalEnabled, value);
  }

  // Sound
  bool get soundEnabled => _prefs.getBool(NotificationPrefsKeys.soundEnabled) ?? true;
  Future<void> setSoundEnabled(bool value) async {
    await _prefs.setBool(NotificationPrefsKeys.soundEnabled, value);
  }

  // Vibration
  bool get vibrationEnabled =>
      _prefs.getBool(NotificationPrefsKeys.vibrationEnabled) ?? true;
  Future<void> setVibrationEnabled(bool value) async {
    await _prefs.setBool(NotificationPrefsKeys.vibrationEnabled, value);
  }

  // Badge
  bool get badgeEnabled => _prefs.getBool(NotificationPrefsKeys.badgeEnabled) ?? true;
  Future<void> setBadgeEnabled(bool value) async {
    await _prefs.setBool(NotificationPrefsKeys.badgeEnabled, value);
  }

  // Quiet hours
  bool get quietHoursEnabled =>
      _prefs.getBool(NotificationPrefsKeys.quietHoursEnabled) ?? false;
  Future<void> setQuietHoursEnabled(bool value) async {
    await _prefs.setBool(NotificationPrefsKeys.quietHoursEnabled, value);
  }

  // Quiet hours start (stored as minutes from midnight)
  int get quietHoursStart =>
      _prefs.getInt(NotificationPrefsKeys.quietHoursStart) ?? 22 * 60; // 10 PM
  Future<void> setQuietHoursStart(int minutes) async {
    await _prefs.setInt(NotificationPrefsKeys.quietHoursStart, minutes);
  }

  // Quiet hours end (stored as minutes from midnight)
  int get quietHoursEnd =>
      _prefs.getInt(NotificationPrefsKeys.quietHoursEnd) ?? 7 * 60; // 7 AM
  Future<void> setQuietHoursEnd(int minutes) async {
    await _prefs.setInt(NotificationPrefsKeys.quietHoursEnd, minutes);
  }

  /// Check if current time is in quiet hours
  bool isInQuietHours() {
    if (!quietHoursEnabled) return false;

    final now = DateTime.now();
    final currentMinutes = now.hour * 60 + now.minute;
    final start = quietHoursStart;
    final end = quietHoursEnd;

    if (start <= end) {
      // Simple case: quiet hours don't span midnight
      return currentMinutes >= start && currentMinutes < end;
    } else {
      // Quiet hours span midnight
      return currentMinutes >= start || currentMinutes < end;
    }
  }

  /// Reset all preferences to defaults
  Future<void> resetToDefaults() async {
    await _prefs.remove(NotificationPrefsKeys.pushEnabled);
    await _prefs.remove(NotificationPrefsKeys.promotionalEnabled);
    await _prefs.remove(NotificationPrefsKeys.transactionalEnabled);
    await _prefs.remove(NotificationPrefsKeys.soundEnabled);
    await _prefs.remove(NotificationPrefsKeys.vibrationEnabled);
    await _prefs.remove(NotificationPrefsKeys.badgeEnabled);
    await _prefs.remove(NotificationPrefsKeys.quietHoursEnabled);
    await _prefs.remove(NotificationPrefsKeys.quietHoursStart);
    await _prefs.remove(NotificationPrefsKeys.quietHoursEnd);
  }
}

/// Provider for NotificationPreferences
@Riverpod(keepAlive: true)
Future<NotificationPreferences> notificationPreferences(Ref ref) async {
  final prefs = await SharedPreferences.getInstance();
  return NotificationPreferences(prefs);
}

/// Provider for push enabled state
@riverpod
class PushNotificationsEnabled extends _$PushNotificationsEnabled {
  @override
  Future<bool> build() async {
    final prefs = await ref.watch(notificationPreferencesProvider.future);
    return prefs.pushEnabled;
  }

  Future<void> toggle() async {
    final prefs = await ref.read(notificationPreferencesProvider.future);
    final newValue = !prefs.pushEnabled;
    await prefs.setPushEnabled(newValue);
    state = AsyncValue.data(newValue);
  }

  Future<void> setEnabled(bool value) async {
    final prefs = await ref.read(notificationPreferencesProvider.future);
    await prefs.setPushEnabled(value);
    state = AsyncValue.data(value);
  }
}

/// Provider for promotional notifications state
@riverpod
class PromotionalNotificationsEnabled extends _$PromotionalNotificationsEnabled {
  @override
  Future<bool> build() async {
    final prefs = await ref.watch(notificationPreferencesProvider.future);
    return prefs.promotionalEnabled;
  }

  Future<void> toggle() async {
    final prefs = await ref.read(notificationPreferencesProvider.future);
    final newValue = !prefs.promotionalEnabled;
    await prefs.setPromotionalEnabled(newValue);
    state = AsyncValue.data(newValue);
  }
}

/// Provider for sound enabled state
@riverpod
class NotificationSoundEnabled extends _$NotificationSoundEnabled {
  @override
  Future<bool> build() async {
    final prefs = await ref.watch(notificationPreferencesProvider.future);
    return prefs.soundEnabled;
  }

  Future<void> toggle() async {
    final prefs = await ref.read(notificationPreferencesProvider.future);
    final newValue = !prefs.soundEnabled;
    await prefs.setSoundEnabled(newValue);
    state = AsyncValue.data(newValue);
  }
}
