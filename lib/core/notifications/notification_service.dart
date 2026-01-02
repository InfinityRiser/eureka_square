import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../storage/app_preferences.dart';
import '../utils/logger.dart';

part 'notification_service.g.dart';

/// Background message handler - must be top-level function
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  AppLogger.info('Handling background message: ${message.messageId}');
}

/// Notification channel for Android
class NotificationChannels {
  static const String generalId = 'general_notifications';
  static const String generalName = 'General Notifications';
  static const String generalDescription = 'General app notifications';

  static const String promotionalId = 'promotional_notifications';
  static const String promotionalName = 'Promotional Notifications';
  static const String promotionalDescription = 'Promotional and marketing notifications';

  static const String transactionalId = 'transactional_notifications';
  static const String transactionalName = 'Transactional Notifications';
  static const String transactionalDescription = 'Important transactional notifications';
}

/// Notification payload model
class NotificationPayload {
  final String? title;
  final String? body;
  final String? imageUrl;
  final Map<String, dynamic>? data;
  final String? actionType;
  final String? actionId;

  NotificationPayload({
    this.title,
    this.body,
    this.imageUrl,
    this.data,
    this.actionType,
    this.actionId,
  });

  factory NotificationPayload.fromRemoteMessage(RemoteMessage message) {
    return NotificationPayload(
      title: message.notification?.title,
      body: message.notification?.body,
      imageUrl: message.notification?.android?.imageUrl ??
          message.notification?.apple?.imageUrl,
      data: message.data,
      actionType: message.data['action_type'],
      actionId: message.data['action_id'],
    );
  }

  factory NotificationPayload.fromJson(Map<String, dynamic> json) {
    return NotificationPayload(
      title: json['title'],
      body: json['body'],
      imageUrl: json['imageUrl'],
      data: json['data'],
      actionType: json['actionType'],
      actionId: json['actionId'],
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'body': body,
        'imageUrl': imageUrl,
        'data': data,
        'actionType': actionType,
        'actionId': actionId,
      };
}

/// Push notification service using Firebase Cloud Messaging
class NotificationService {
  final FirebaseMessaging _messaging;
  final FlutterLocalNotificationsPlugin _localNotifications;

  final _notificationController = StreamController<NotificationPayload>.broadcast();
  Stream<NotificationPayload> get notificationStream => _notificationController.stream;

  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  NotificationService({
    required FirebaseMessaging messaging,
    required FlutterLocalNotificationsPlugin localNotifications,
    required AppPreferences preferences, // Keep in constructor for future use
  })  : _messaging = messaging,
        _localNotifications = localNotifications;

  /// Initialize the notification service
  Future<void> initialize() async {
    // Setup background handler
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Initialize local notifications
    await _initializeLocalNotifications();

    // Setup FCM handlers
    _setupFCMHandlers();

    // Get FCM token
    await _getFCMToken();

    // Subscribe to topics
    await _subscribeToDefaultTopics();

    AppLogger.info('NotificationService initialized');
  }

  /// Initialize local notifications plugin
  Future<void> _initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create Android notification channels
    if (Platform.isAndroid) {
      await _createAndroidNotificationChannels();
    }
  }

  /// Create Android notification channels
  Future<void> _createAndroidNotificationChannels() async {
    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin == null) return;

    await androidPlugin.createNotificationChannel(
      const AndroidNotificationChannel(
        NotificationChannels.generalId,
        NotificationChannels.generalName,
        description: NotificationChannels.generalDescription,
        importance: Importance.high,
      ),
    );

    await androidPlugin.createNotificationChannel(
      const AndroidNotificationChannel(
        NotificationChannels.promotionalId,
        NotificationChannels.promotionalName,
        description: NotificationChannels.promotionalDescription,
        importance: Importance.defaultImportance,
      ),
    );

    await androidPlugin.createNotificationChannel(
      const AndroidNotificationChannel(
        NotificationChannels.transactionalId,
        NotificationChannels.transactionalName,
        description: NotificationChannels.transactionalDescription,
        importance: Importance.max,
      ),
    );
  }

  /// Setup FCM message handlers
  void _setupFCMHandlers() {
    // Foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Message opened app
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

    // Handle initial message (app opened from terminated state)
    _handleInitialMessage();

    // Token refresh
    _messaging.onTokenRefresh.listen(_onTokenRefresh);
  }

  /// Handle foreground messages
  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    AppLogger.info('Foreground message received: ${message.messageId}');

    final payload = NotificationPayload.fromRemoteMessage(message);
    _notificationController.add(payload);

    // Show local notification
    await _showLocalNotification(message);
  }

  /// Handle message that opened the app
  void _handleMessageOpenedApp(RemoteMessage message) {
    AppLogger.info('Message opened app: ${message.messageId}');

    final payload = NotificationPayload.fromRemoteMessage(message);
    _notificationController.add(payload);

    // Handle navigation based on payload
    _handleNotificationAction(payload);
  }

  /// Handle initial message when app is opened from terminated state
  Future<void> _handleInitialMessage() async {
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      AppLogger.info('Initial message: ${initialMessage.messageId}');

      final payload = NotificationPayload.fromRemoteMessage(initialMessage);
      _notificationController.add(payload);

      // Handle navigation
      _handleNotificationAction(payload);
    }
  }

  /// Show local notification for foreground messages
  Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    final androidDetails = AndroidNotificationDetails(
      NotificationChannels.generalId,
      NotificationChannels.generalName,
      channelDescription: NotificationChannels.generalDescription,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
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

    await _localNotifications.show(
      message.hashCode,
      notification.title,
      notification.body,
      details,
      payload: jsonEncode(NotificationPayload.fromRemoteMessage(message).toJson()),
    );
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    AppLogger.info('Notification tapped: ${response.payload}');

    if (response.payload != null) {
      try {
        final data = jsonDecode(response.payload!) as Map<String, dynamic>;
        final payload = NotificationPayload.fromJson(data);
        _handleNotificationAction(payload);
      } catch (e) {
        AppLogger.error('Error parsing notification payload', error: e);
      }
    }
  }

  /// Handle notification action based on payload
  void _handleNotificationAction(NotificationPayload payload) {
    final actionType = payload.actionType;
    final actionId = payload.actionId;

    if (actionType == null) return;

    AppLogger.info('Handling notification action: $actionType, id: $actionId');

    // Add navigation logic here based on action type
    // Example:
    // switch (actionType) {
    //   case 'open_profile':
    //     navigatorKey.currentState?.pushNamed('/profile');
    //     break;
    //   case 'open_order':
    //     navigatorKey.currentState?.pushNamed('/order/$actionId');
    //     break;
    // }
  }

  /// Get FCM token
  Future<String?> _getFCMToken() async {
    try {
      _fcmToken = await _messaging.getToken();
      if (_fcmToken != null) {
        AppLogger.info('FCM Token: $_fcmToken');
        await _saveTokenToServer(_fcmToken!);
      }
      return _fcmToken;
    } catch (e) {
      AppLogger.error('Error getting FCM token', error: e);
      return null;
    }
  }

  /// Handle token refresh
  Future<void> _onTokenRefresh(String token) async {
    AppLogger.info('FCM Token refreshed: $token');
    _fcmToken = token;
    await _saveTokenToServer(token);
  }

  /// Save token to server
  Future<void> _saveTokenToServer(String token) async {
    // TODO: Implement API call to save token to your backend
    AppLogger.debug('Saving FCM token to server: $token');
  }

  /// Subscribe to default topics
  Future<void> _subscribeToDefaultTopics() async {
    await subscribeToTopic('general');

    if (kDebugMode) {
      await subscribeToTopic('debug');
    }
  }

  /// Request notification permissions
  Future<NotificationPermissionStatus> requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    AppLogger.info('Notification permission: ${settings.authorizationStatus}');

    switch (settings.authorizationStatus) {
      case AuthorizationStatus.authorized:
        return NotificationPermissionStatus.granted;
      case AuthorizationStatus.provisional:
        return NotificationPermissionStatus.provisional;
      case AuthorizationStatus.denied:
        return NotificationPermissionStatus.denied;
      case AuthorizationStatus.notDetermined:
        return NotificationPermissionStatus.notDetermined;
    }
  }

  /// Check if notifications are enabled
  Future<bool> areNotificationsEnabled() async {
    final settings = await _messaging.getNotificationSettings();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  /// Subscribe to a topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      AppLogger.info('Subscribed to topic: $topic');
    } catch (e) {
      AppLogger.error('Error subscribing to topic: $topic', error: e);
    }
  }

  /// Unsubscribe from a topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      AppLogger.info('Unsubscribed from topic: $topic');
    } catch (e) {
      AppLogger.error('Error unsubscribing from topic: $topic', error: e);
    }
  }

  /// Delete FCM token (e.g., on logout)
  Future<void> deleteToken() async {
    try {
      await _messaging.deleteToken();
      _fcmToken = null;
      AppLogger.info('FCM token deleted');
    } catch (e) {
      AppLogger.error('Error deleting FCM token', error: e);
    }
  }

  /// Get notification settings
  Future<NotificationSettings> getSettings() async {
    return await _messaging.getNotificationSettings();
  }

  /// Clear all notifications
  Future<void> clearAllNotifications() async {
    await _localNotifications.cancelAll();
  }

  /// Dispose resources
  void dispose() {
    _notificationController.close();
  }
}

/// Notification permission status
enum NotificationPermissionStatus {
  granted,
  denied,
  provisional,
  notDetermined,
}

/// Provider for FlutterLocalNotificationsPlugin
@Riverpod(keepAlive: true)
FlutterLocalNotificationsPlugin localNotificationsPlugin(Ref ref) {
  return FlutterLocalNotificationsPlugin();
}

/// Provider for FirebaseMessaging
@Riverpod(keepAlive: true)
FirebaseMessaging firebaseMessaging(Ref ref) {
  return FirebaseMessaging.instance;
}

/// Provider for NotificationService
@Riverpod(keepAlive: true)
Future<NotificationService> notificationService(Ref ref) async {
  final messaging = ref.watch(firebaseMessagingProvider);
  final localNotifications = ref.watch(localNotificationsPluginProvider);
  final preferences = await ref.watch(appPreferencesProvider.future);

  final service = NotificationService(
    messaging: messaging,
    localNotifications: localNotifications,
    preferences: preferences,
  );

  await service.initialize();

  ref.onDispose(() {
    service.dispose();
  });

  return service;
}

/// Provider for notification stream
@riverpod
Stream<NotificationPayload> notificationStream(Ref ref) async* {
  final service = await ref.watch(notificationServiceProvider.future);
  yield* service.notificationStream;
}

/// Provider for FCM token
@riverpod
Future<String?> fcmToken(Ref ref) async {
  final service = await ref.watch(notificationServiceProvider.future);
  return service.fcmToken;
}

/// Provider for notification permission status
@riverpod
Future<bool> notificationsEnabled(Ref ref) async {
  final service = await ref.watch(notificationServiceProvider.future);
  return service.areNotificationsEnabled();
}
