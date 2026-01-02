import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// A/B Testing and Feature Flags Service
class ABTestingService {
  static final ABTestingService _instance = ABTestingService._internal();
  factory ABTestingService() => _instance;
  ABTestingService._internal();

  FirebaseRemoteConfig? _remoteConfig;
  bool _initialized = false;

  /// Default values for remote config
  final Map<String, dynamic> _defaults = {
    // Feature flags
    'enable_dark_mode': true,
    'enable_push_notifications': true,
    'enable_offline_mode': true,

    // A/B test variants
    'home_screen_layout': 'grid', // 'list' or 'grid'
    'onboarding_flow': 'standard', // 'standard' or 'simplified'
    'checkout_button_color': 'blue', // 'blue' or 'green'
    // Configuration values
    'api_timeout_seconds': 30,
    'max_retry_attempts': 3,
    'cache_duration_hours': 24,

    // Content
    'welcome_message': 'Welcome to Eureka Square!',
    'feature_announcement': '',
  };

  /// Initialize Remote Config
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      _remoteConfig = FirebaseRemoteConfig.instance;

      await _remoteConfig!.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: kDebugMode
              ? Duration
                    .zero // No cache in debug
              : const Duration(hours: 1), // 1 hour cache in production
        ),
      );

      await _remoteConfig!.setDefaults(_defaults);

      // Fetch and activate
      await _remoteConfig!.fetchAndActivate();

      _initialized = true;
      debugPrint('🧪 A/B Testing Service initialized');

      if (kDebugMode) {
        _printAllConfigs();
      }
    } catch (e) {
      debugPrint('❌ Failed to initialize Remote Config: $e');
      // Continue with defaults
      _initialized = true;
    }
  }

  // ═══════════════════════════════════════════════════════
  // FEATURE FLAGS
  // ═══════════════════════════════════════════════════════

  /// Check if a feature is enabled
  bool isFeatureEnabled(String featureName) {
    return getBool(featureName);
  }

  /// Get feature variant (for A/B tests)
  String getVariant(String testName) {
    return getString(testName);
  }

  // ═══════════════════════════════════════════════════════
  // VALUE GETTERS (Type-safe)
  // ═══════════════════════════════════════════════════════

  bool getBool(String key) {
    try {
      return _remoteConfig?.getBool(key) ?? (_defaults[key] as bool? ?? false);
    } catch (e) {
      debugPrint('❌ Error getting bool for $key: $e');
      return _defaults[key] as bool? ?? false;
    }
  }

  String getString(String key) {
    try {
      return _remoteConfig?.getString(key) ?? (_defaults[key] as String? ?? '');
    } catch (e) {
      debugPrint('❌ Error getting string for $key: $e');
      return _defaults[key] as String? ?? '';
    }
  }

  int getInt(String key) {
    try {
      return _remoteConfig?.getInt(key) ?? (_defaults[key] as int? ?? 0);
    } catch (e) {
      debugPrint('❌ Error getting int for $key: $e');
      return _defaults[key] as int? ?? 0;
    }
  }

  double getDouble(String key) {
    try {
      return _remoteConfig?.getDouble(key) ?? (_defaults[key] as double? ?? 0.0);
    } catch (e) {
      debugPrint('❌ Error getting double for $key: $e');
      return _defaults[key] as double? ?? 0.0;
    }
  }

  // ═══════════════════════════════════════════════════════
  // COMMON FEATURE FLAGS (Type-safe wrappers)
  // ═══════════════════════════════════════════════════════

  bool get isDarkModeEnabled => getBool('enable_dark_mode');
  bool get isPushNotificationsEnabled => getBool('enable_push_notifications');
  bool get isOfflineModeEnabled => getBool('enable_offline_mode');

  String get homeScreenLayout => getString('home_screen_layout');
  String get onboardingFlow => getString('onboarding_flow');
  String get checkoutButtonColor => getString('checkout_button_color');

  int get apiTimeoutSeconds => getInt('api_timeout_seconds');
  int get maxRetryAttempts => getInt('max_retry_attempts');
  int get cacheDurationHours => getInt('cache_duration_hours');

  String get welcomeMessage => getString('welcome_message');
  String get featureAnnouncement => getString('feature_announcement');

  // ═══════════════════════════════════════════════════════
  // A/B TEST HELPERS
  // ═══════════════════════════════════════════════════════

  /// Check if user is in A or B group for a test
  bool isInTestGroup(String testName, String groupName) {
    return getVariant(testName) == groupName;
  }

  /// Execute code based on A/B test variant
  T runABTest<T>({
    required String testName,
    required Map<String, T Function()> variants,
    required T Function() defaultVariant,
  }) {
    final variant = getVariant(testName);
    final variantFunction = variants[variant];

    if (variantFunction != null) {
      debugPrint('🧪 A/B Test: $testName = $variant');
      return variantFunction();
    }

    debugPrint('🧪 A/B Test: $testName = default');
    return defaultVariant();
  }

  // ═══════════════════════════════════════════════════════
  // MANUAL FETCH (for real-time updates)
  // ═══════════════════════════════════════════════════════

  /// Fetch latest config from server
  Future<bool> fetchConfig() async {
    try {
      final activated = await _remoteConfig?.fetchAndActivate() ?? false;
      debugPrint('🔄 Remote Config fetched and activated: $activated');
      return activated;
    } catch (e) {
      debugPrint('❌ Failed to fetch Remote Config: $e');
      return false;
    }
  }

  /// Get all config values (for debugging)
  Map<String, dynamic> getAllConfigs() {
    final configs = <String, dynamic>{};
    for (final key in _defaults.keys) {
      configs[key] = _remoteConfig?.getValue(key).asString() ?? _defaults[key];
    }
    return configs;
  }

  void _printAllConfigs() {
    debugPrint('📋 Current Remote Config:');
    getAllConfigs().forEach((key, value) {
      debugPrint('   $key: $value');
    });
  }
}

/// Feature flag widget wrapper
class FeatureFlag extends StatelessWidget {
  final String featureName;
  final Widget enabled;
  final Widget? disabled;

  const FeatureFlag({super.key, required this.featureName, required this.enabled, this.disabled});

  @override
  Widget build(BuildContext context) {
    final isEnabled = ABTestingService().isFeatureEnabled(featureName);
    return isEnabled ? enabled : (disabled ?? const SizedBox.shrink());
  }
}

/// A/B test widget wrapper
class ABTestWidget extends StatelessWidget {
  final String testName;
  final Map<String, Widget> variants;
  final Widget defaultVariant;

  const ABTestWidget({
    super.key,
    required this.testName,
    required this.variants,
    required this.defaultVariant,
  });

  @override
  Widget build(BuildContext context) {
    return ABTestingService().runABTest(
      testName: testName,
      variants: variants.map((key, widget) => MapEntry(key, () => widget)),
      defaultVariant: () => defaultVariant,
    );
  }
}



/// Usage Examples:
/// 
/// ```dart
/// // Initialize
/// await ABTestingService().initialize();
/// 
/// // Feature flags
/// if (ABTestingService().isDarkModeEnabled) {
///   // Show dark mode option
/// }
/// 
/// if (ABTestingService().isFeatureEnabled('new_checkout_flow')) {
///   // Use new checkout
/// } else {
///   // Use old checkout
/// }
/// 
/// // Get configuration
/// final timeout = ABTestingService().apiTimeoutSeconds;
/// final message = ABTestingService().welcomeMessage;
/// 
/// // A/B testing
/// final layout = ABTestingService().runABTest(
///   testName: 'home_layout',
///   variants: {
///     'grid': () => GridLayout(),
///     'list': () => ListLayout(),
///   },
///   defaultVariant: () => GridLayout(),
/// );
/// 
/// // Widget-based feature flag
/// FeatureFlag(
///   featureName: 'dark_mode',
///   enabled: DarkModeToggle(),
///   disabled: SizedBox.shrink(),
/// )
/// 
/// // Widget-based A/B test
/// ABTestWidget(
///   testName: 'button_color',
///   variants: {
///     'blue': ElevatedButton(
///       style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
///       child: Text('Buy Now'),
///     ),
///     'green': ElevatedButton(
///       style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
///       child: Text('Buy Now'),
///     ),
///   },
///   defaultVariant: ElevatedButton(child: Text('Buy Now')),
/// )
/// 
/// // Manual refresh
/// await ABTestingService().fetchConfig();
/// ```
/// 
/// Firebase Console Setup:
/// 1. Go to Firebase Console → Remote Config
/// 2. Add parameters with default values
/// 3. Create conditions for A/B tests
/// 4. Publish changes
/// 5. Monitor in Firebase console
