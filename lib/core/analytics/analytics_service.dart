import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

/// Enterprise analytics service supporting multiple providers
class AnalyticsService {
  static final AnalyticsService _instance = AnalyticsService._internal();
  factory AnalyticsService() => _instance;
  AnalyticsService._internal();

  FirebaseAnalytics? _firebaseAnalytics;
  bool _initialized = false;
  String? _userId;

  /// Initialize analytics
  Future<void> initialize() async {
    if (_initialized) return;

    _firebaseAnalytics = FirebaseAnalytics.instance;

    _initialized = true;
    debugPrint('📊 Analytics Service initialized');
  }

  /// Set user ID for tracking
  Future<void> setUserId(String? userId) async {
    _userId = userId;
    await _firebaseAnalytics?.setUserId(id: userId);
    debugPrint('👤 Analytics userId set: $userId');
  }

  /// Set user properties
  Future<void> setUserProperty({required String name, required String value}) async {
    await _firebaseAnalytics?.setUserProperty(name: name, value: value);
    debugPrint('🏷️ User property: $name = $value');
  }

  /// Log custom event
  Future<void> logEvent({required String name, Map<String, Object>? parameters}) async {
    await _firebaseAnalytics?.logEvent(name: name, parameters: parameters);

    if (kDebugMode) {
      debugPrint('📊 Event: $name');
      if (parameters != null) {
        debugPrint('   Parameters: $parameters');
      }
    }
  }

  // ═══════════════════════════════════════════════════════
  // PRE-DEFINED EVENTS (Following Google Analytics standards)
  // ═══════════════════════════════════════════════════════

  /// Screen view tracking
  Future<void> logScreenView({required String screenName, String? screenClass}) async {
    await _firebaseAnalytics?.logScreenView(screenName: screenName, screenClass: screenClass);
    debugPrint('📱 Screen: $screenName');
  }

  /// User login
  Future<void> logLogin(String method) async {
    await logEvent(name: 'login', parameters: {'method': method});
  }

  /// User signup
  Future<void> logSignUp(String method) async {
    await logEvent(name: 'sign_up', parameters: {'method': method});
  }

  /// Purchase event
  Future<void> logPurchase({
    required String itemId,
    required String itemName,
    required double value,
    required String currency,
  }) async {
    await logEvent(
      name: 'purchase',
      parameters: {'item_id': itemId, 'item_name': itemName, 'value': value, 'currency': currency},
    );
  }

  /// Add to cart
  Future<void> logAddToCart({
    required String itemId,
    required String itemName,
    required double value,
  }) async {
    await logEvent(
      name: 'add_to_cart',
      parameters: {'item_id': itemId, 'item_name': itemName, 'value': value},
    );
  }

  /// Search event
  Future<void> logSearch(String searchTerm) async {
    await logEvent(name: 'search', parameters: {'search_term': searchTerm});
  }

  /// Share event
  Future<void> logShare({
    required String contentType,
    required String itemId,
    String? method,
  }) async {
    await logEvent(
      name: 'share',
      parameters: {
        'content_type': contentType,
        'item_id': itemId,
        if (method != null) 'method': method,
      },
    );
  }

  /// Level up (gaming)
  Future<void> logLevelUp(int level) async {
    await logEvent(name: 'level_up', parameters: {'level': level});
  }

  /// Tutorial begin/complete
  Future<void> logTutorialBegin() async {
    await logEvent(name: 'tutorial_begin');
  }

  Future<void> logTutorialComplete() async {
    await logEvent(name: 'tutorial_complete');
  }

  /// App open
  Future<void> logAppOpen() async {
    await logEvent(name: 'app_open');
  }

  // ═══════════════════════════════════════════════════════
  // CUSTOM BUSINESS EVENTS
  // ═══════════════════════════════════════════════════════

  /// Feature usage tracking
  Future<void> logFeatureUsed(String featureName) async {
    await logEvent(name: 'feature_used', parameters: {'feature_name': featureName});
  }

  /// Error tracking
  Future<void> logError({
    required String errorType,
    required String errorMessage,
    String? location,
  }) async {
    await logEvent(
      name: 'error_occurred',
      parameters: {
        'error_type': errorType,
        'error_message': errorMessage,
        if (location != null) 'location': location,
      },
    );
  }

  /// API call tracking
  Future<void> logApiCall({
    required String endpoint,
    required int statusCode,
    required int durationMs,
  }) async {
    await logEvent(
      name: 'api_call',
      parameters: {'endpoint': endpoint, 'status_code': statusCode, 'duration_ms': durationMs},
    );
  }

  /// Button click tracking
  Future<void> logButtonClick(String buttonName) async {
    await logEvent(name: 'button_click', parameters: {'button_name': buttonName});
  }

  /// Get Firebase Analytics Observer (for navigation tracking)
  FirebaseAnalyticsObserver getNavigatorObserver() {
    return FirebaseAnalyticsObserver(analytics: _firebaseAnalytics!);
  }
}

/// Extension for easy analytics logging
extension AnalyticsContext on Object {
  void trackEvent(String name, [Map<String, Object>? parameters]) {
    AnalyticsService().logEvent(name: name, parameters: parameters);
  }
}

/// Usage Examples:
/// 
/// ```dart
/// // Initialize
/// await AnalyticsService().initialize();
/// 
/// // Set user
/// await AnalyticsService().setUserId('user_123');
/// await AnalyticsService().setUserProperty(
///   name: 'user_type',
///   value: 'premium',
/// );
/// 
/// // Track events
/// await AnalyticsService().logScreenView(screenName: 'home');
/// await AnalyticsService().logLogin('email');
/// await AnalyticsService().logSearch('flutter tutorial');
/// 
/// // Custom events
/// await AnalyticsService().logFeatureUsed('dark_mode');
/// await AnalyticsService().logButtonClick('share_button');
/// 
/// // In router (main.dart)
/// MaterialApp.router(
///   routerConfig: router,
///   navigatorObservers: [
///     AnalyticsService().getNavigatorObserver(),
///   ],
/// );
/// ```
