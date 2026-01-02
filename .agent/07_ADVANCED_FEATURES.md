# 🚀 ADVANCED FEATURES FRAMEWORK
## Enterprise Mobile Capabilities for 2026-2035

**Target Standards**: Netflix • Apple • Google • Alibaba  
**Platform Support**: iOS 17+ • Android 14+ • Web • Desktop

---

## 🔗 DEEP LINKING & UNIVERSAL LINKS

### Configuration Strategy

```dart
/// core/navigation/deep_link_handler.dart

@singleton
class DeepLinkHandler {
  final GoRouter _router;
  final AnalyticsManager _analytics;
  
  DeepLinkHandler(this._router, this._analytics);
  
  /// Handle incoming deep links
  Future<void> handleDeepLink(Uri uri) async {
    AppLogger.info('Deep link received: $uri', tag: 'DeepLink');
    
    // Track deep link analytics
    _analytics.logEvent('deep_link_opened', {
      'scheme': uri.scheme,
      'host': uri.host,
      'path': uri.path,
      'query': uri.queryParameters.toString(),
    });
    
    // Parse and navigate
    final route = _parseDeepLink(uri);
    if (route != null) {
      _router.go(route);
    }
  }
  
  String? _parseDeepLink(Uri uri) {
    // Handle different URL schemes
    // eurekasquare://product/123
    // https://eurekasquare.com/product/123
    
    final path = uri.path;
    final pathSegments = uri.pathSegments;
    
    if (pathSegments.isEmpty) return '/';
    
    switch (pathSegments.first) {
      case 'product':
        if (pathSegments.length > 1) {
          return '/product/${pathSegments[1]}';
        }
        return '/products';
      
      case 'category':
        if (pathSegments.length > 1) {
          return '/category/${pathSegments[1]}';
        }
        return '/categories';
      
      case 'user':
        if (pathSegments.length > 1) {
          return '/profile/${pathSegments[1]}';
        }
        return '/profile';
      
      case 'order':
        if (pathSegments.length > 1) {
          return '/orders/${pathSegments[1]}';
        }
        return '/orders';
      
      case 'promo':
        final code = uri.queryParameters['code'];
        if (code != null) {
          return '/checkout?promo=$code';
        }
        return '/';
      
      case 'reset-password':
        final token = uri.queryParameters['token'];
        if (token != null) {
          return '/auth/reset-password?token=$token';
        }
        return '/auth/login';
      
      default:
        return '/$path';
    }
  }
}
```

### iOS Universal Links Configuration:

```json
// apple-app-site-association (hosted at /.well-known/)
{
  "applinks": {
    "apps": [],
    "details": [
      {
        "appIDs": ["TEAMID.com.infinityriser.eurekasquare"],
        "components": [
          {
            "/": "/product/*",
            "comment": "Product deep links"
          },
          {
            "/": "/category/*",
            "comment": "Category deep links"
          },
          {
            "/": "/user/*",
            "comment": "User profile deep links"
          },
          {
            "/": "/order/*",
            "comment": "Order deep links"
          },
          {
            "/": "/promo",
            "?": { "code": "*" },
            "comment": "Promo code deep links"
          },
          {
            "/": "/reset-password",
            "?": { "token": "*" },
            "comment": "Password reset deep links"
          }
        ]
      }
    ]
  },
  "webcredentials": {
    "apps": ["TEAMID.com.infinityriser.eurekasquare"]
  }
}
```

### Android App Links Configuration:

```xml
<!-- android/app/src/main/AndroidManifest.xml -->
<manifest>
  <application>
    <activity
      android:name=".MainActivity"
      android:launchMode="singleTop">
      
      <!-- Deep link scheme -->
      <intent-filter>
        <action android:name="android.intent.action.VIEW" />
        <category android:name="android.intent.category.DEFAULT" />
        <category android:name="android.intent.category.BROWSABLE" />
        <data android:scheme="eurekasquare" />
      </intent-filter>
      
      <!-- Universal links / App Links -->
      <intent-filter android:autoVerify="true">
        <action android:name="android.intent.action.VIEW" />
        <category android:name="android.intent.category.DEFAULT" />
        <category android:name="android.intent.category.BROWSABLE" />
        <data android:scheme="https" />
        <data android:host="eurekasquare.com" />
        <data android:host="www.eurekasquare.com" />
      </intent-filter>
      
    </activity>
  </application>
</manifest>
```

```json
// assetlinks.json (hosted at /.well-known/)
[
  {
    "relation": ["delegate_permission/common.handle_all_urls"],
    "target": {
      "namespace": "android_app",
      "package_name": "com.infinityriser.eurekasquare",
      "sha256_cert_fingerprints": [
        "SHA256_FINGERPRINT_RELEASE",
        "SHA256_FINGERPRINT_DEBUG"
      ]
    }
  }
]
```

### GoRouter Deep Link Integration:

```dart
/// app/app_router.dart

@riverpod
GoRouter appRouter(Ref ref) {
  final authState = ref.watch(authStateProvider);
  
  return GoRouter(
    initialLocation: '/splash',
    debugLogDiagnostics: true,
    
    // Handle incoming deep links
    redirect: (context, state) {
      final isAuthenticated = authState.valueOrNull?.isAuthenticated ?? false;
      final path = state.matchedLocation;
      
      // Protected routes that require authentication
      final protectedRoutes = ['/orders', '/profile', '/checkout', '/settings'];
      final isProtectedRoute = protectedRoutes.any((r) => path.startsWith(r));
      
      if (!isAuthenticated && isProtectedRoute) {
        // Store deep link to redirect after login
        ref.read(pendingDeepLinkProvider.notifier).state = path;
        return '/auth/login';
      }
      
      return null;
    },
    
    routes: [
      GoRoute(
        path: '/product/:id',
        name: 'product',
        builder: (context, state) {
          final productId = state.pathParameters['id']!;
          return ProductDetailScreen(productId: productId);
        },
      ),
      GoRoute(
        path: '/category/:id',
        name: 'category',
        builder: (context, state) {
          final categoryId = state.pathParameters['id']!;
          return CategoryScreen(categoryId: categoryId);
        },
      ),
      GoRoute(
        path: '/promo',
        name: 'promo',
        redirect: (context, state) {
          final code = state.uri.queryParameters['code'];
          if (code != null) {
            // Apply promo code and redirect to checkout
            return '/checkout?promo=$code';
          }
          return '/';
        },
      ),
      // ... other routes
    ],
  );
}
```

---

## 🔔 PUSH NOTIFICATIONS

### Multi-Provider Push System:

```dart
/// core/notifications/push_notification_service.dart

@singleton
class PushNotificationService {
  final FirebaseMessaging _firebaseMessaging;
  final LocalNotificationService _localNotifications;
  final AnalyticsManager _analytics;
  final DeepLinkHandler _deepLinkHandler;
  
  PushNotificationService(
    this._firebaseMessaging,
    this._localNotifications,
    this._analytics,
    this._deepLinkHandler,
  );
  
  Future<void> initialize() async {
    // Request permission
    final settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
      announcement: true,
      carPlay: true,
      criticalAlert: false,
    );
    
    AppLogger.info(
      'Push permission: ${settings.authorizationStatus}',
      tag: 'Push',
    );
    
    // Get FCM token
    final token = await _firebaseMessaging.getToken();
    AppLogger.info('FCM Token: $token', tag: 'Push');
    
    // Save token to backend
    await _registerToken(token);
    
    // Listen for token refresh
    _firebaseMessaging.onTokenRefresh.listen(_registerToken);
    
    // Configure message handlers
    await _configureMessageHandlers();
  }
  
  Future<void> _configureMessageHandlers() async {
    // Foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    
    // Background messages (when app is in background)
    FirebaseMessaging.onBackgroundMessage(_handleBackgroundMessage);
    
    // Message opened app (user tapped notification)
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);
    
    // Check if app was opened from terminated state via notification
    final initialMessage = await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      _handleMessageOpenedApp(initialMessage);
    }
  }
  
  void _handleForegroundMessage(RemoteMessage message) {
    AppLogger.info('Foreground message: ${message.messageId}', tag: 'Push');
    
    _analytics.logEvent('push_received', {
      'message_id': message.messageId,
      'title': message.notification?.title,
      'app_state': 'foreground',
    });
    
    // Show local notification
    _localNotifications.show(
      id: message.hashCode,
      title: message.notification?.title ?? 'Notification',
      body: message.notification?.body ?? '',
      payload: jsonEncode(message.data),
    );
  }
  
  void _handleMessageOpenedApp(RemoteMessage message) {
    AppLogger.info('Message opened app: ${message.messageId}', tag: 'Push');
    
    _analytics.logEvent('push_opened', {
      'message_id': message.messageId,
      'title': message.notification?.title,
    });
    
    // Handle deep link from notification
    final deepLink = message.data['deep_link'] as String?;
    if (deepLink != null) {
      _deepLinkHandler.handleDeepLink(Uri.parse(deepLink));
    }
  }
  
  Future<void> _registerToken(String? token) async {
    if (token == null) return;
    
    try {
      // Send token to backend
      // await _apiService.registerPushToken(token);
      
      // Store locally
      await SecureStorage.write(key: 'fcm_token', value: token);
    } catch (e) {
      AppLogger.error('Failed to register FCM token', error: e, tag: 'Push');
    }
  }
  
  /// Subscribe to topic
  Future<void> subscribeToTopic(String topic) async {
    await _firebaseMessaging.subscribeToTopic(topic);
    AppLogger.info('Subscribed to topic: $topic', tag: 'Push');
  }
  
  /// Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    await _firebaseMessaging.unsubscribeFromTopic(topic);
    AppLogger.info('Unsubscribed from topic: $topic', tag: 'Push');
  }
}

/// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> _handleBackgroundMessage(RemoteMessage message) async {
  AppLogger.info('Background message: ${message.messageId}', tag: 'Push');
  // Handle background message - limited operations allowed
}
```

### Local Notifications:

```dart
/// core/notifications/local_notification_service.dart

@singleton
class LocalNotificationService {
  final FlutterLocalNotificationsPlugin _notifications;
  
  LocalNotificationService() : _notifications = FlutterLocalNotificationsPlugin();
  
  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    
    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
    
    // Create notification channels (Android)
    await _createNotificationChannels();
  }
  
  Future<void> _createNotificationChannels() async {
    const channels = [
      AndroidNotificationChannel(
        'high_importance',
        'High Importance Notifications',
        description: 'Important notifications that require immediate attention',
        importance: Importance.high,
      ),
      AndroidNotificationChannel(
        'default',
        'Default Notifications',
        description: 'General app notifications',
        importance: Importance.defaultImportance,
      ),
      AndroidNotificationChannel(
        'silent',
        'Silent Notifications',
        description: 'Background updates that don\'t require attention',
        importance: Importance.low,
        playSound: false,
      ),
    ];
    
    for (final channel in channels) {
      await _notifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }
  }
  
  Future<void> show({
    required int id,
    required String title,
    required String body,
    String? payload,
    String channelId = 'default',
  }) async {
    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelId == 'high_importance' ? 'High Importance' : 'Default',
      importance: channelId == 'high_importance' ? Importance.high : Importance.defaultImportance,
      priority: channelId == 'high_importance' ? Priority.high : Priority.defaultPriority,
    );
    
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    
    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    
    await _notifications.show(id, title, body, details, payload: payload);
  }
  
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? payload,
  }) async {
    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails('scheduled', 'Scheduled Notifications'),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
  }
  
  void _onNotificationTapped(NotificationResponse response) {
    final payload = response.payload;
    if (payload != null) {
      try {
        final data = jsonDecode(payload) as Map<String, dynamic>;
        final deepLink = data['deep_link'] as String?;
        if (deepLink != null) {
          // Navigate to deep link
        }
      } catch (_) {}
    }
  }
}
```

---

## 🌍 INTERNATIONALIZATION (i18n)

### ARB-Based Localization:

```dart
/// lib/l10n/app_en.arb
{
  "@@locale": "en",
  "appTitle": "Eureka Square",
  "@appTitle": {
    "description": "The app title"
  },
  "welcomeMessage": "Welcome, {name}!",
  "@welcomeMessage": {
    "description": "Welcome message with user name",
    "placeholders": {
      "name": {
        "type": "String",
        "example": "John"
      }
    }
  },
  "itemCount": "{count, plural, =0{No items} =1{1 item} other{{count} items}}",
  "@itemCount": {
    "description": "Number of items",
    "placeholders": {
      "count": {
        "type": "int"
      }
    }
  },
  "lastUpdated": "Last updated {date}",
  "@lastUpdated": {
    "description": "Last updated timestamp",
    "placeholders": {
      "date": {
        "type": "DateTime",
        "format": "yMMMd"
      }
    }
  },
  "price": "{amount}",
  "@price": {
    "description": "Formatted price",
    "placeholders": {
      "amount": {
        "type": "double",
        "format": "currency",
        "optionalParameters": {
          "symbol": "$",
          "decimalDigits": 2
        }
      }
    }
  }
}
```

### Localization Service:

```dart
/// core/localization/localization_service.dart

@riverpod
class LocalizationState extends _$LocalizationState {
  static const supportedLocales = [
    Locale('en', 'US'),
    Locale('es', 'ES'),
    Locale('fr', 'FR'),
    Locale('de', 'DE'),
    Locale('pt', 'BR'),
    Locale('ja', 'JP'),
    Locale('ko', 'KR'),
    Locale('zh', 'CN'),
    Locale('ar', 'SA'), // RTL
    Locale('hi', 'IN'),
  ];
  
  @override
  Locale build() {
    // Load saved locale or use device locale
    final savedLocale = ref.watch(savedLocaleProvider);
    if (savedLocale != null) {
      return savedLocale;
    }
    
    // Get device locale
    final deviceLocale = WidgetsBinding.instance.platformDispatcher.locale;
    
    // Check if device locale is supported
    if (supportedLocales.contains(deviceLocale)) {
      return deviceLocale;
    }
    
    // Check if language is supported (without country)
    final languageMatch = supportedLocales.firstWhereOrNull(
      (l) => l.languageCode == deviceLocale.languageCode,
    );
    
    return languageMatch ?? const Locale('en', 'US');
  }
  
  Future<void> setLocale(Locale locale) async {
    // Validate locale is supported
    if (!supportedLocales.contains(locale)) {
      throw ArgumentError('Unsupported locale: $locale');
    }
    
    // Save preference
    await ref.read(localeStorageProvider).saveLocale(locale);
    
    // Update state
    state = locale;
    
    // Track analytics
    ref.read(analyticsProvider).logEvent('locale_changed', {
      'locale': locale.toString(),
    });
  }
  
  bool get isRTL {
    const rtlLanguages = ['ar', 'he', 'fa', 'ur'];
    return rtlLanguages.contains(state.languageCode);
  }
}

/// Usage in app
class EurekaSquareApp extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localizationStateProvider);
    final localizationState = ref.watch(localizationStateProvider.notifier);
    
    return MaterialApp.router(
      locale: locale,
      supportedLocales: LocalizationState.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return Directionality(
          textDirection: localizationState.isRTL 
              ? TextDirection.rtl 
              : TextDirection.ltr,
          child: child!,
        );
      },
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
```

### RTL Support:

```dart
/// shared/widgets/rtl_aware_widget.dart

class RTLAwareWidget extends ConsumerWidget {
  final Widget child;
  
  const RTLAwareWidget({required this.child, super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isRTL = ref.watch(localizationStateProvider.notifier).isRTL;
    
    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: child,
    );
  }
}

/// RTL-aware padding
extension RTLPadding on EdgeInsets {
  EdgeInsetsDirectional toDirectional() {
    return EdgeInsetsDirectional.only(
      start: left,
      end: right,
      top: top,
      bottom: bottom,
    );
  }
}

/// RTL-aware icon
class DirectionalIcon extends StatelessWidget {
  final IconData icon;
  final IconData? rtlIcon;
  final double? size;
  final Color? color;
  
  const DirectionalIcon({
    required this.icon,
    this.rtlIcon,
    this.size,
    this.color,
    super.key,
  });
  
  @override
  Widget build(BuildContext context) {
    final isRTL = Directionality.of(context) == TextDirection.rtl;
    
    return Icon(
      isRTL && rtlIcon != null ? rtlIcon : icon,
      size: size,
      color: color,
    );
  }
}
```

---

## ⏰ BACKGROUND TASKS

### WorkManager Integration:

```dart
/// core/background/background_task_service.dart

@singleton
class BackgroundTaskService {
  Future<void> initialize() async {
    await Workmanager().initialize(
      _callbackDispatcher,
      isInDebugMode: kDebugMode,
    );
    
    // Register periodic tasks
    await _registerPeriodicTasks();
  }
  
  Future<void> _registerPeriodicTasks() async {
    // Sync data every 15 minutes
    await Workmanager().registerPeriodicTask(
      'sync_data',
      'syncDataTask',
      frequency: const Duration(minutes: 15),
      constraints: Constraints(
        networkType: NetworkType.connected,
        requiresBatteryNotLow: true,
      ),
      existingWorkPolicy: ExistingWorkPolicy.keep,
    );
    
    // Clean cache daily
    await Workmanager().registerPeriodicTask(
      'clean_cache',
      'cleanCacheTask',
      frequency: const Duration(hours: 24),
      constraints: Constraints(
        requiresCharging: true,
      ),
    );
    
    // Upload analytics daily
    await Workmanager().registerPeriodicTask(
      'upload_analytics',
      'uploadAnalyticsTask',
      frequency: const Duration(hours: 24),
      constraints: Constraints(
        networkType: NetworkType.unmetered,
      ),
    );
  }
  
  /// Schedule one-time task
  Future<void> scheduleTask({
    required String taskName,
    required String taskType,
    Duration? initialDelay,
    Map<String, dynamic>? inputData,
    Constraints? constraints,
  }) async {
    await Workmanager().registerOneOffTask(
      taskName,
      taskType,
      initialDelay: initialDelay ?? Duration.zero,
      inputData: inputData,
      constraints: constraints,
    );
  }
  
  /// Cancel task
  Future<void> cancelTask(String taskName) async {
    await Workmanager().cancelByUniqueName(taskName);
  }
  
  /// Cancel all tasks
  Future<void> cancelAllTasks() async {
    await Workmanager().cancelAll();
  }
}

/// Background task callback dispatcher
@pragma('vm:entry-point')
void _callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    try {
      switch (taskName) {
        case 'syncDataTask':
          return await _syncData();
        case 'cleanCacheTask':
          return await _cleanCache();
        case 'uploadAnalyticsTask':
          return await _uploadAnalytics();
        case 'downloadContentTask':
          return await _downloadContent(inputData);
        default:
          return Future.value(false);
      }
    } catch (e) {
      // Log error
      return Future.value(false);
    }
  });
}

Future<bool> _syncData() async {
  // Sync pending changes
  // Pull latest data
  return true;
}

Future<bool> _cleanCache() async {
  // Clear old cache files
  // Free up storage
  return true;
}

Future<bool> _uploadAnalytics() async {
  // Send queued analytics events
  return true;
}

Future<bool> _downloadContent(Map<String, dynamic>? data) async {
  // Download content for offline use
  return true;
}
```

---

## 💾 CACHING & OFFLINE STRATEGY

### Multi-Layer Cache:

```dart
/// core/cache/cache_manager.dart

enum CachePolicy {
  cacheFirst,      // Return cache, then fetch
  networkFirst,    // Fetch first, fallback to cache
  cacheOnly,       // Only return cached data
  networkOnly,     // Only fetch from network
  staleWhileRevalidate, // Return stale cache while fetching fresh
}

@singleton
class CacheManager {
  final HiveInterface _hive;
  final AppDatabase _database;
  final Map<String, CacheEntry> _memoryCache = {};
  
  static const defaultTtl = Duration(hours: 1);
  static const maxMemoryCacheSize = 100;
  
  CacheManager(this._hive, this._database);
  
  /// Get cached data with policy
  Future<T?> get<T>({
    required String key,
    required Future<T> Function() fetcher,
    CachePolicy policy = CachePolicy.cacheFirst,
    Duration? ttl,
  }) async {
    switch (policy) {
      case CachePolicy.cacheFirst:
        return _cacheFirst(key, fetcher, ttl);
      case CachePolicy.networkFirst:
        return _networkFirst(key, fetcher, ttl);
      case CachePolicy.cacheOnly:
        return _cacheOnly(key);
      case CachePolicy.networkOnly:
        return _networkOnly(key, fetcher, ttl);
      case CachePolicy.staleWhileRevalidate:
        return _staleWhileRevalidate(key, fetcher, ttl);
    }
  }
  
  Future<T?> _cacheFirst<T>(
    String key,
    Future<T> Function() fetcher,
    Duration? ttl,
  ) async {
    // Check memory cache
    final memoryEntry = _memoryCache[key];
    if (memoryEntry != null && !memoryEntry.isExpired) {
      return memoryEntry.data as T?;
    }
    
    // Check disk cache
    final diskEntry = await _getDiskCache(key);
    if (diskEntry != null && !diskEntry.isExpired) {
      _memoryCache[key] = diskEntry;
      return diskEntry.data as T?;
    }
    
    // Fetch from network
    try {
      final data = await fetcher();
      await _setCache(key, data, ttl ?? defaultTtl);
      return data;
    } catch (e) {
      // Return stale cache if available
      if (diskEntry != null) {
        return diskEntry.data as T?;
      }
      rethrow;
    }
  }
  
  Future<T?> _networkFirst<T>(
    String key,
    Future<T> Function() fetcher,
    Duration? ttl,
  ) async {
    try {
      final data = await fetcher();
      await _setCache(key, data, ttl ?? defaultTtl);
      return data;
    } catch (e) {
      // Fallback to cache
      final cachedEntry = await _getDiskCache(key);
      if (cachedEntry != null) {
        return cachedEntry.data as T?;
      }
      rethrow;
    }
  }
  
  Future<T?> _cacheOnly<T>(String key) async {
    final entry = _memoryCache[key] ?? await _getDiskCache(key);
    return entry?.data as T?;
  }
  
  Future<T?> _networkOnly<T>(
    String key,
    Future<T> Function() fetcher,
    Duration? ttl,
  ) async {
    final data = await fetcher();
    await _setCache(key, data, ttl ?? defaultTtl);
    return data;
  }
  
  Future<T?> _staleWhileRevalidate<T>(
    String key,
    Future<T> Function() fetcher,
    Duration? ttl,
  ) async {
    // Return cached data immediately
    final cached = _memoryCache[key] ?? await _getDiskCache(key);
    
    // Fetch in background
    fetcher().then((data) {
      _setCache(key, data, ttl ?? defaultTtl);
    }).catchError((_) {});
    
    return cached?.data as T?;
  }
  
  Future<void> _setCache(String key, dynamic data, Duration ttl) async {
    final entry = CacheEntry(
      data: data,
      timestamp: DateTime.now(),
      ttl: ttl,
    );
    
    // Memory cache with size limit
    if (_memoryCache.length >= maxMemoryCacheSize) {
      _evictOldestMemoryCache();
    }
    _memoryCache[key] = entry;
    
    // Disk cache
    final box = await _hive.openBox('cache');
    await box.put(key, entry.toJson());
  }
  
  Future<CacheEntry?> _getDiskCache(String key) async {
    final box = await _hive.openBox('cache');
    final json = box.get(key) as Map<String, dynamic>?;
    if (json != null) {
      return CacheEntry.fromJson(json);
    }
    return null;
  }
  
  void _evictOldestMemoryCache() {
    if (_memoryCache.isEmpty) return;
    
    String? oldestKey;
    DateTime? oldestTime;
    
    for (final entry in _memoryCache.entries) {
      if (oldestTime == null || entry.value.timestamp.isBefore(oldestTime)) {
        oldestKey = entry.key;
        oldestTime = entry.value.timestamp;
      }
    }
    
    if (oldestKey != null) {
      _memoryCache.remove(oldestKey);
    }
  }
  
  /// Clear all cache
  Future<void> clearAll() async {
    _memoryCache.clear();
    final box = await _hive.openBox('cache');
    await box.clear();
  }
  
  /// Clear expired cache
  Future<void> clearExpired() async {
    _memoryCache.removeWhere((_, entry) => entry.isExpired);
    
    final box = await _hive.openBox('cache');
    final keys = box.keys.toList();
    
    for (final key in keys) {
      final json = box.get(key) as Map<String, dynamic>?;
      if (json != null) {
        final entry = CacheEntry.fromJson(json);
        if (entry.isExpired) {
          await box.delete(key);
        }
      }
    }
  }
}

@freezed
class CacheEntry with _$CacheEntry {
  const CacheEntry._();
  
  const factory CacheEntry({
    required dynamic data,
    required DateTime timestamp,
    required Duration ttl,
  }) = _CacheEntry;
  
  bool get isExpired => DateTime.now().isAfter(timestamp.add(ttl));
  
  factory CacheEntry.fromJson(Map<String, dynamic> json) => _$CacheEntryFromJson(json);
}
```

---

## 🎨 THEMING & DARK MODE

### Dynamic Theme System:

```dart
/// core/theme/theme_manager.dart

@riverpod
class ThemeState extends _$ThemeState {
  @override
  ThemeMode build() {
    // Load saved preference
    final savedMode = ref.watch(savedThemeModeProvider);
    return savedMode ?? ThemeMode.system;
  }
  
  Future<void> setThemeMode(ThemeMode mode) async {
    await ref.read(themeStorageProvider).saveThemeMode(mode);
    state = mode;
    
    ref.read(analyticsProvider).logEvent('theme_changed', {
      'mode': mode.name,
    });
  }
  
  void toggleTheme() {
    final newMode = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    setThemeMode(newMode);
  }
}

/// Dynamic color scheme from wallpaper (Android 12+)
@riverpod
Future<ColorScheme?> dynamicColorScheme(Ref ref, Brightness brightness) async {
  if (Platform.isAndroid) {
    final corePalette = await DynamicColorPlugin.getCorePalette();
    if (corePalette != null) {
      return CorePaletteToColorScheme.corePaletteToColorScheme(
        corePalette,
        brightness: brightness,
      );
    }
  }
  return null;
}

/// Adaptive theme that uses dynamic colors when available
class AdaptiveTheme {
  static ThemeData light({ColorScheme? dynamicColorScheme}) {
    final colorScheme = dynamicColorScheme ?? _defaultLightColorScheme;
    
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: Brightness.light,
      textTheme: _textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withOpacity(0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        type: BottomNavigationBarType.fixed,
        backgroundColor: colorScheme.surface,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurfaceVariant,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
  
  static ThemeData dark({ColorScheme? dynamicColorScheme}) {
    final colorScheme = dynamicColorScheme ?? _defaultDarkColorScheme;
    
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: Brightness.dark,
      textTheme: _textTheme,
      // ... same structure as light theme
    );
  }
  
  static const _defaultLightColorScheme = ColorScheme.light(
    primary: Color(0xFF6750A4),
    primaryContainer: Color(0xFFEADDFF),
    secondary: Color(0xFF625B71),
    secondaryContainer: Color(0xFFE8DEF8),
    tertiary: Color(0xFF7D5260),
    tertiaryContainer: Color(0xFFFFD8E4),
    error: Color(0xFFB3261E),
    surface: Color(0xFFFFFBFE),
    onPrimary: Color(0xFFFFFFFF),
    onSecondary: Color(0xFFFFFFFF),
    onSurface: Color(0xFF1C1B1F),
    onError: Color(0xFFFFFFFF),
  );
  
  static const _defaultDarkColorScheme = ColorScheme.dark(
    primary: Color(0xFFD0BCFF),
    primaryContainer: Color(0xFF4F378B),
    secondary: Color(0xFFCCC2DC),
    secondaryContainer: Color(0xFF4A4458),
    tertiary: Color(0xFFEFB8C8),
    tertiaryContainer: Color(0xFF633B48),
    error: Color(0xFFF2B8B5),
    surface: Color(0xFF1C1B1F),
    onPrimary: Color(0xFF381E72),
    onSecondary: Color(0xFF332D41),
    onSurface: Color(0xFFE6E1E5),
    onError: Color(0xFF601410),
  );
  
  static const _textTheme = TextTheme(
    displayLarge: TextStyle(fontSize: 57, fontWeight: FontWeight.w400),
    displayMedium: TextStyle(fontSize: 45, fontWeight: FontWeight.w400),
    displaySmall: TextStyle(fontSize: 36, fontWeight: FontWeight.w400),
    headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w400),
    headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w400),
    headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w400),
    titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
    titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
    bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
    bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
    bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
    labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
    labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
  );
}
```

---

## ♿ ACCESSIBILITY (A11y)

### Accessibility Guidelines:

```dart
/// shared/widgets/accessible_button.dart

class AccessibleButton extends StatelessWidget {
  final String label;
  final String? semanticLabel;
  final VoidCallback? onPressed;
  final Widget child;
  final bool excludeFromSemantics;
  
  const AccessibleButton({
    required this.label,
    required this.child,
    this.semanticLabel,
    this.onPressed,
    this.excludeFromSemantics = false,
    super.key,
  });
  
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel ?? label,
      button: true,
      enabled: onPressed != null,
      excludeSemantics: excludeFromSemantics,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            // Minimum touch target size per WCAG
            constraints: const BoxConstraints(
              minWidth: 48,
              minHeight: 48,
            ),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

/// Accessibility checker mixin
mixin AccessibilityChecker {
  void checkAccessibility(BuildContext context) {
    if (kDebugMode) {
      // Check color contrast
      final theme = Theme.of(context);
      _checkColorContrast(theme);
      
      // Check touch targets
      _checkTouchTargets(context);
    }
  }
  
  void _checkColorContrast(ThemeData theme) {
    // WCAG AA requires 4.5:1 for normal text, 3:1 for large text
    final primaryContrast = _calculateContrast(
      theme.colorScheme.primary,
      theme.colorScheme.onPrimary,
    );
    
    if (primaryContrast < 4.5) {
      debugPrint('⚠️ A11y Warning: Primary color contrast is $primaryContrast (min 4.5)');
    }
  }
  
  double _calculateContrast(Color color1, Color color2) {
    final l1 = color1.computeLuminance();
    final l2 = color2.computeLuminance();
    final lighter = l1 > l2 ? l1 : l2;
    final darker = l1 > l2 ? l2 : l1;
    return (lighter + 0.05) / (darker + 0.05);
  }
  
  void _checkTouchTargets(BuildContext context) {
    // Recommend minimum 48x48 touch targets
  }
}

/// Screen reader announcements
class A11yAnnouncer {
  static void announce(String message, {bool assertive = false}) {
    SemanticsService.announce(
      message,
      assertive ? TextDirection.ltr : TextDirection.ltr,
    );
  }
  
  static void announceRouteChange(String routeName) {
    announce('Navigated to $routeName');
  }
  
  static void announceError(String error) {
    announce('Error: $error', assertive: true);
  }
  
  static void announceSuccess(String message) {
    announce(message);
  }
}
```

---

## 🎛️ FEATURE FLAGS & A/B TESTING

### Feature Flag Service:

```dart
/// core/feature_flags/feature_flag_service.dart

@singleton
class FeatureFlagService {
  final FirebaseRemoteConfig _remoteConfig;
  final LaunchDarklyClient? _launchDarkly;
  final Map<String, dynamic> _localOverrides = {};
  
  FeatureFlagService(this._remoteConfig, [this._launchDarkly]);
  
  Future<void> initialize() async {
    // Configure remote config
    await _remoteConfig.setConfigSettings(RemoteConfigSettings(
      fetchTimeout: const Duration(seconds: 10),
      minimumFetchInterval: const Duration(hours: 1),
    ));
    
    // Set defaults
    await _remoteConfig.setDefaults(_defaultFlags);
    
    // Fetch and activate
    await _remoteConfig.fetchAndActivate();
    
    // Listen for real-time updates
    _remoteConfig.onConfigUpdated.listen((event) async {
      await _remoteConfig.activate();
      AppLogger.info('Remote config updated: ${event.updatedKeys}', tag: 'FeatureFlags');
    });
  }
  
  /// Check if feature is enabled
  bool isEnabled(String featureKey) {
    // Check local overrides first (for testing)
    if (_localOverrides.containsKey(featureKey)) {
      return _localOverrides[featureKey] as bool;
    }
    
    // Check LaunchDarkly if available
    if (_launchDarkly != null) {
      return _launchDarkly!.boolVariation(featureKey, false);
    }
    
    // Fallback to Firebase Remote Config
    return _remoteConfig.getBool(featureKey);
  }
  
  /// Get string config value
  String getString(String key, {String defaultValue = ''}) {
    if (_localOverrides.containsKey(key)) {
      return _localOverrides[key] as String;
    }
    return _remoteConfig.getString(key);
  }
  
  /// Get int config value
  int getInt(String key, {int defaultValue = 0}) {
    if (_localOverrides.containsKey(key)) {
      return _localOverrides[key] as int;
    }
    return _remoteConfig.getInt(key);
  }
  
  /// Get JSON config value
  Map<String, dynamic> getJson(String key) {
    final value = getString(key);
    if (value.isEmpty) return {};
    return jsonDecode(value) as Map<String, dynamic>;
  }
  
  /// Set local override (for testing)
  void setOverride(String key, dynamic value) {
    _localOverrides[key] = value;
  }
  
  /// Clear local overrides
  void clearOverrides() {
    _localOverrides.clear();
  }
  
  static const _defaultFlags = {
    // Feature flags
    'feature_new_checkout': false,
    'feature_dark_mode': true,
    'feature_biometric_login': true,
    'feature_social_sharing': true,
    'feature_offline_mode': true,
    
    // Config values
    'config_api_timeout': 30,
    'config_max_cache_age': 3600,
    'config_min_app_version': '1.0.0',
    
    // A/B test variants
    'ab_onboarding_variant': 'control',
    'ab_checkout_button_color': '#6750A4',
  };
}

/// Feature flag widget wrapper
class FeatureFlag extends ConsumerWidget {
  final String feature;
  final Widget enabled;
  final Widget? disabled;
  
  const FeatureFlag({
    required this.feature,
    required this.enabled,
    this.disabled,
    super.key,
  });
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEnabled = ref.watch(featureFlagProvider(feature));
    
    if (isEnabled) {
      return enabled;
    }
    
    return disabled ?? const SizedBox.shrink();
  }
}

/// A/B Test widget
class ABTest extends ConsumerWidget {
  final String experimentKey;
  final Map<String, Widget> variants;
  final Widget defaultVariant;
  
  const ABTest({
    required this.experimentKey,
    required this.variants,
    required this.defaultVariant,
    super.key,
  });
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final variant = ref.watch(abTestVariantProvider(experimentKey));
    
    // Track impression
    ref.read(analyticsProvider).logEvent('ab_test_impression', {
      'experiment': experimentKey,
      'variant': variant,
    });
    
    return variants[variant] ?? defaultVariant;
  }
}
```

---

## 🔒 REMOTE CONFIGURATION

### Config Categories:

```yaml
# Remote configuration structure

feature_flags:
  new_checkout_flow: true
  biometric_auth: true
  social_login: true
  dark_mode: true
  offline_mode: true

app_config:
  api_timeout_seconds: 30
  max_retry_attempts: 3
  cache_duration_hours: 24
  min_supported_version: "1.0.0"
  force_update_version: "0.9.0"
  maintenance_mode: false
  maintenance_message: ""

ab_tests:
  onboarding:
    enabled: true
    variants:
      - name: "control"
        weight: 50
      - name: "variant_a"
        weight: 25
      - name: "variant_b"
        weight: 25
  
  checkout_button:
    enabled: true
    variants:
      - name: "green"
        weight: 50
        config: { "color": "#4CAF50" }
      - name: "blue"
        weight: 50
        config: { "color": "#2196F3" }

ui_config:
  primary_color: "#6750A4"
  home_banner_url: "https://..."
  promo_enabled: true
  promo_message: "50% off today!"

api_config:
  base_url: "https://api.eurekasquare.com"
  cdn_url: "https://cdn.eurekasquare.com"
  socket_url: "wss://socket.eurekasquare.com"
```

---

**CONTINUE TO:** `02_DEVOPS_CICD.md` for comprehensive CI/CD pipeline and `03_SECURITY_COMPLIANCE.md` for security framework.
