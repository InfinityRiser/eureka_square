import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../utils/logger.dart';

part 'feature_flag_service.g.dart';

/// Feature flag keys
abstract class FeatureFlags {
  static const String darkMode = 'feature_dark_mode';
  static const String biometricLogin = 'feature_biometric_login';
  static const String socialLogin = 'feature_social_login';
  static const String offlineMode = 'feature_offline_mode';
  static const String newCheckout = 'feature_new_checkout';
  static const String pushNotifications = 'feature_push_notifications';
}

/// Remote config keys
abstract class RemoteConfigKeys {
  static const String apiTimeout = 'config_api_timeout';
  static const String maxRetryAttempts = 'config_max_retry_attempts';
  static const String cacheDurationHours = 'config_cache_duration_hours';
  static const String minSupportedVersion = 'config_min_supported_version';
  static const String maintenanceMode = 'config_maintenance_mode';
  static const String maintenanceMessage = 'config_maintenance_message';
}

/// Feature flag service for managing feature flags and remote config
class FeatureFlagService {
  final Map<String, dynamic> _flags = {};
  final Map<String, dynamic> _localOverrides = {};
  bool _isInitialized = false;

  /// Default flag values
  static const Map<String, dynamic> _defaults = {
    // Feature flags
    FeatureFlags.darkMode: true,
    FeatureFlags.biometricLogin: true,
    FeatureFlags.socialLogin: true,
    FeatureFlags.offlineMode: true,
    FeatureFlags.newCheckout: false,
    FeatureFlags.pushNotifications: true,

    // Remote config
    RemoteConfigKeys.apiTimeout: 30,
    RemoteConfigKeys.maxRetryAttempts: 3,
    RemoteConfigKeys.cacheDurationHours: 24,
    RemoteConfigKeys.minSupportedVersion: '1.0.0',
    RemoteConfigKeys.maintenanceMode: false,
    RemoteConfigKeys.maintenanceMessage: '',
  };

  /// Initialize with default values
  Future<void> initialize() async {
    if (_isInitialized) return;

    // Load defaults
    _flags.addAll(_defaults);

    // In production, fetch from remote config service
    // await _fetchRemoteConfig();

    _isInitialized = true;
    AppLogger.info('Feature flags initialized', tag: 'FeatureFlags');
  }

  /// Check if a feature is enabled
  bool isEnabled(String key) {
    // Check local overrides first (for testing)
    if (_localOverrides.containsKey(key)) {
      return _localOverrides[key] as bool;
    }

    return _flags[key] as bool? ?? false;
  }

  /// Get a string config value
  String getString(String key, {String defaultValue = ''}) {
    if (_localOverrides.containsKey(key)) {
      return _localOverrides[key] as String;
    }

    return _flags[key] as String? ?? defaultValue;
  }

  /// Get an int config value
  int getInt(String key, {int defaultValue = 0}) {
    if (_localOverrides.containsKey(key)) {
      return _localOverrides[key] as int;
    }

    return _flags[key] as int? ?? defaultValue;
  }

  /// Get a double config value
  double getDouble(String key, {double defaultValue = 0.0}) {
    if (_localOverrides.containsKey(key)) {
      return _localOverrides[key] as double;
    }

    final value = _flags[key];
    if (value is int) return value.toDouble();
    return value as double? ?? defaultValue;
  }

  /// Get a bool config value
  bool getBool(String key, {bool defaultValue = false}) {
    if (_localOverrides.containsKey(key)) {
      return _localOverrides[key] as bool;
    }

    return _flags[key] as bool? ?? defaultValue;
  }

  /// Set a local override (for testing/debugging)
  void setOverride(String key, dynamic value) {
    _localOverrides[key] = value;
    AppLogger.debug('Feature flag override: $key = $value', tag: 'FeatureFlags');
  }

  /// Clear a specific local override
  void clearOverride(String key) {
    _localOverrides.remove(key);
  }

  /// Clear all local overrides
  void clearAllOverrides() {
    _localOverrides.clear();
  }

  /// Get all current flag values (for debugging)
  Map<String, dynamic> getAllFlags() {
    return {..._flags, ..._localOverrides};
  }

  // Convenience getters

  bool get isDarkModeEnabled => isEnabled(FeatureFlags.darkMode);
  bool get isBiometricLoginEnabled => isEnabled(FeatureFlags.biometricLogin);
  bool get isSocialLoginEnabled => isEnabled(FeatureFlags.socialLogin);
  bool get isOfflineModeEnabled => isEnabled(FeatureFlags.offlineMode);
  bool get isNewCheckoutEnabled => isEnabled(FeatureFlags.newCheckout);
  bool get isPushNotificationsEnabled => isEnabled(FeatureFlags.pushNotifications);

  int get apiTimeout => getInt(RemoteConfigKeys.apiTimeout, defaultValue: 30);
  int get maxRetryAttempts => getInt(RemoteConfigKeys.maxRetryAttempts, defaultValue: 3);
  int get cacheDurationHours => getInt(RemoteConfigKeys.cacheDurationHours, defaultValue: 24);
  String get minSupportedVersion => getString(RemoteConfigKeys.minSupportedVersion, defaultValue: '1.0.0');
  bool get isMaintenanceMode => getBool(RemoteConfigKeys.maintenanceMode);
  String get maintenanceMessage => getString(RemoteConfigKeys.maintenanceMessage);
}

/// Provider for FeatureFlagService
@Riverpod(keepAlive: true)
FeatureFlagService featureFlagService(Ref ref) {
  final service = FeatureFlagService();
  service.initialize();
  return service;
}

/// Provider to check if a specific feature is enabled
@riverpod
bool featureEnabled(Ref ref, String featureKey) {
  final service = ref.watch(featureFlagServiceProvider);
  return service.isEnabled(featureKey);
}
