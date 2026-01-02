# 📊 OBSERVABILITY & MONITORING FRAMEWORK
## Enterprise-Grade Monitoring for 2026-2035

**Target Standards**: Netflix • Apple • Google • Alibaba  
**Uptime Target**: 99.99%  
**MTTR Target**: <15 minutes

---

## 🎯 OBSERVABILITY PILLARS

```
┌─────────────────────────────────────────────────────────────────┐
│                    OBSERVABILITY STACK                          │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│   ┌─────────────┐  ┌─────────────┐  ┌─────────────┐           │
│   │   METRICS   │  │    LOGS     │  │   TRACES    │           │
│   │             │  │             │  │             │           │
│   │ • Counters  │  │ • App logs  │  │ • Spans     │           │
│   │ • Gauges    │  │ • Error logs│  │ • Context   │           │
│   │ • Histograms│  │ • Audit logs│  │ • Timing    │           │
│   └──────┬──────┘  └──────┬──────┘  └──────┬──────┘           │
│          │                │                │                   │
│          └────────────────┼────────────────┘                   │
│                           │                                     │
│                    ┌──────▼──────┐                              │
│                    │  ALERTING   │                              │
│                    │             │                              │
│                    │ • PagerDuty │                              │
│                    │ • Slack     │                              │
│                    │ • Email     │                              │
│                    └─────────────┘                              │
└─────────────────────────────────────────────────────────────────┘
```

---

## 🔥 CRASH REPORTING

### Multi-Provider Strategy

```dart
/// core/error/crash_reporter.dart

import 'dart:async';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

abstract class CrashReporter {
  Future<void> initialize();
  Future<void> recordError(dynamic exception, StackTrace? stackTrace, {bool fatal = false});
  Future<void> recordFlutterError(FlutterErrorDetails details);
  void setUserId(String? userId);
  void setCustomKey(String key, dynamic value);
  void log(String message);
}

/// Composite crash reporter - sends to multiple services
class CompositeCrashReporter implements CrashReporter {
  final List<CrashReporter> _reporters = [];
  
  void addReporter(CrashReporter reporter) {
    _reporters.add(reporter);
  }
  
  @override
  Future<void> initialize() async {
    await Future.wait(_reporters.map((r) => r.initialize()));
  }
  
  @override
  Future<void> recordError(
    dynamic exception, 
    StackTrace? stackTrace, {
    bool fatal = false,
  }) async {
    await Future.wait(
      _reporters.map((r) => r.recordError(exception, stackTrace, fatal: fatal)),
    );
  }
  
  @override
  Future<void> recordFlutterError(FlutterErrorDetails details) async {
    await Future.wait(_reporters.map((r) => r.recordFlutterError(details)));
  }
  
  @override
  void setUserId(String? userId) {
    for (final reporter in _reporters) {
      reporter.setUserId(userId);
    }
  }
  
  @override
  void setCustomKey(String key, dynamic value) {
    for (final reporter in _reporters) {
      reporter.setCustomKey(key, value);
    }
  }
  
  @override
  void log(String message) {
    for (final reporter in _reporters) {
      reporter.log(message);
    }
  }
}

/// Firebase Crashlytics implementation
class FirebaseCrashReporter implements CrashReporter {
  late final FirebaseCrashlytics _crashlytics;
  
  @override
  Future<void> initialize() async {
    _crashlytics = FirebaseCrashlytics.instance;
    await _crashlytics.setCrashlyticsCollectionEnabled(true);
  }
  
  @override
  Future<void> recordError(
    dynamic exception, 
    StackTrace? stackTrace, {
    bool fatal = false,
  }) async {
    await _crashlytics.recordError(
      exception, 
      stackTrace,
      fatal: fatal,
      reason: 'Non-fatal error',
    );
  }
  
  @override
  Future<void> recordFlutterError(FlutterErrorDetails details) async {
    await _crashlytics.recordFlutterFatalError(details);
  }
  
  @override
  void setUserId(String? userId) {
    _crashlytics.setUserIdentifier(userId ?? '');
  }
  
  @override
  void setCustomKey(String key, dynamic value) {
    _crashlytics.setCustomKey(key, value.toString());
  }
  
  @override
  void log(String message) {
    _crashlytics.log(message);
  }
}

/// Sentry implementation
class SentryCrashReporter implements CrashReporter {
  final String dsn;
  
  SentryCrashReporter({required this.dsn});
  
  @override
  Future<void> initialize() async {
    await SentryFlutter.init(
      (options) {
        options.dsn = dsn;
        options.tracesSampleRate = 1.0;
        options.profilesSampleRate = 1.0;
        options.attachStacktrace = true;
        options.sendDefaultPii = false;
        options.environment = AppEnvironment.current.name;
      },
    );
  }
  
  @override
  Future<void> recordError(
    dynamic exception, 
    StackTrace? stackTrace, {
    bool fatal = false,
  }) async {
    await Sentry.captureException(
      exception,
      stackTrace: stackTrace,
      withScope: (scope) {
        scope.level = fatal ? SentryLevel.fatal : SentryLevel.error;
      },
    );
  }
  
  @override
  Future<void> recordFlutterError(FlutterErrorDetails details) async {
    await Sentry.captureException(
      details.exception,
      stackTrace: details.stack,
    );
  }
  
  @override
  void setUserId(String? userId) {
    Sentry.configureScope((scope) {
      scope.setUser(userId != null ? SentryUser(id: userId) : null);
    });
  }
  
  @override
  void setCustomKey(String key, dynamic value) {
    Sentry.configureScope((scope) {
      scope.setTag(key, value.toString());
    });
  }
  
  @override
  void log(String message) {
    Sentry.addBreadcrumb(Breadcrumb(message: message));
  }
}
```

### Bootstrap Integration:

```dart
/// bootstrap.dart

Future<void> bootstrap() async {
  // Initialize crash reporting first
  final crashReporter = CompositeCrashReporter()
    ..addReporter(FirebaseCrashReporter())
    ..addReporter(SentryCrashReporter(dsn: AppConfig.sentryDsn));
  
  await crashReporter.initialize();
  
  // Capture Flutter errors
  FlutterError.onError = (details) {
    crashReporter.recordFlutterError(details);
    FlutterError.presentError(details);
  };
  
  // Capture async errors
  PlatformDispatcher.instance.onError = (error, stack) {
    crashReporter.recordError(error, stack, fatal: true);
    return true;
  };
  
  // Run in error zone
  runZonedGuarded(
    () => runApp(
      ProviderScope(
        overrides: [
          crashReporterProvider.overrideWithValue(crashReporter),
        ],
        child: const EurekaSquareApp(),
      ),
    ),
    (error, stackTrace) {
      crashReporter.recordError(error, stackTrace);
    },
  );
}
```

---

## 📈 ANALYTICS FRAMEWORK

### Multi-Provider Analytics:

```dart
/// core/analytics/analytics_service.dart

/// Base analytics event
@freezed
class AnalyticsEvent with _$AnalyticsEvent {
  const factory AnalyticsEvent({
    required String name,
    Map<String, dynamic>? parameters,
    DateTime? timestamp,
  }) = _AnalyticsEvent;
}

/// Analytics service interface
abstract class AnalyticsProvider {
  Future<void> initialize();
  void logEvent(AnalyticsEvent event);
  void setUserId(String? userId);
  void setUserProperty(String name, String? value);
  void setCurrentScreen(String screenName, {String? screenClass});
}

/// Composite analytics manager
@singleton
class AnalyticsManager {
  final List<AnalyticsProvider> _providers = [];
  final Queue<AnalyticsEvent> _eventQueue = Queue();
  bool _isInitialized = false;
  
  void addProvider(AnalyticsProvider provider) {
    _providers.add(provider);
  }
  
  Future<void> initialize() async {
    await Future.wait(_providers.map((p) => p.initialize()));
    _isInitialized = true;
    
    // Flush queued events
    while (_eventQueue.isNotEmpty) {
      final event = _eventQueue.removeFirst();
      _logEventToProviders(event);
    }
  }
  
  void logEvent(String name, [Map<String, dynamic>? parameters]) {
    final event = AnalyticsEvent(
      name: name,
      parameters: parameters,
      timestamp: DateTime.now(),
    );
    
    if (_isInitialized) {
      _logEventToProviders(event);
    } else {
      _eventQueue.add(event);
    }
  }
  
  void _logEventToProviders(AnalyticsEvent event) {
    for (final provider in _providers) {
      try {
        provider.logEvent(event);
      } catch (e) {
        // Log error but don't crash
        AppLogger.error('Analytics error', error: e, tag: 'Analytics');
      }
    }
  }
  
  void setUserId(String? userId) {
    for (final provider in _providers) {
      provider.setUserId(userId);
    }
  }
  
  void setUserProperty(String name, String? value) {
    for (final provider in _providers) {
      provider.setUserProperty(name, value);
    }
  }
  
  void setCurrentScreen(String screenName, {String? screenClass}) {
    for (final provider in _providers) {
      provider.setCurrentScreen(screenName, screenClass: screenClass);
    }
    
    logEvent('screen_view', {
      'screen_name': screenName,
      if (screenClass != null) 'screen_class': screenClass,
    });
  }
}

/// Firebase Analytics provider
class FirebaseAnalyticsProvider implements AnalyticsProvider {
  late final FirebaseAnalytics _analytics;
  
  @override
  Future<void> initialize() async {
    _analytics = FirebaseAnalytics.instance;
    await _analytics.setAnalyticsCollectionEnabled(true);
  }
  
  @override
  void logEvent(AnalyticsEvent event) {
    _analytics.logEvent(
      name: event.name,
      parameters: event.parameters,
    );
  }
  
  @override
  void setUserId(String? userId) {
    _analytics.setUserId(id: userId);
  }
  
  @override
  void setUserProperty(String name, String? value) {
    _analytics.setUserProperty(name: name, value: value);
  }
  
  @override
  void setCurrentScreen(String screenName, {String? screenClass}) {
    _analytics.setCurrentScreen(
      screenName: screenName,
      screenClassOverride: screenClass,
    );
  }
}

/// Amplitude provider
class AmplitudeAnalyticsProvider implements AnalyticsProvider {
  final String apiKey;
  late final Amplitude _amplitude;
  
  AmplitudeAnalyticsProvider({required this.apiKey});
  
  @override
  Future<void> initialize() async {
    _amplitude = Amplitude.getInstance();
    await _amplitude.init(apiKey);
    await _amplitude.trackingSessionEvents(true);
  }
  
  @override
  void logEvent(AnalyticsEvent event) {
    _amplitude.logEvent(
      event.name,
      eventProperties: event.parameters,
    );
  }
  
  @override
  void setUserId(String? userId) {
    _amplitude.setUserId(userId);
  }
  
  @override
  void setUserProperty(String name, String? value) {
    _amplitude.setUserProperties({name: value});
  }
  
  @override
  void setCurrentScreen(String screenName, {String? screenClass}) {
    // Amplitude tracks screens as events
    _amplitude.logEvent('Screen Viewed', eventProperties: {
      'screen_name': screenName,
      'screen_class': screenClass,
    });
  }
}

/// Mixpanel provider
class MixpanelAnalyticsProvider implements AnalyticsProvider {
  final String token;
  late final Mixpanel _mixpanel;
  
  MixpanelAnalyticsProvider({required this.token});
  
  @override
  Future<void> initialize() async {
    _mixpanel = await Mixpanel.init(token, trackAutomaticEvents: true);
  }
  
  @override
  void logEvent(AnalyticsEvent event) {
    _mixpanel.track(event.name, properties: event.parameters);
  }
  
  @override
  void setUserId(String? userId) {
    if (userId != null) {
      _mixpanel.identify(userId);
    } else {
      _mixpanel.reset();
    }
  }
  
  @override
  void setUserProperty(String name, String? value) {
    _mixpanel.getPeople().set(name, value);
  }
  
  @override
  void setCurrentScreen(String screenName, {String? screenClass}) {
    _mixpanel.track('Screen View', properties: {
      'screen_name': screenName,
      'screen_class': screenClass,
    });
  }
}
```

### Standard Events Catalog:

```dart
/// core/analytics/events.dart

/// Standard analytics events following industry conventions
abstract class AnalyticsEvents {
  // Authentication
  static const String login = 'login';
  static const String logout = 'logout';
  static const String signUp = 'sign_up';
  static const String passwordReset = 'password_reset';
  
  // Engagement
  static const String screenView = 'screen_view';
  static const String buttonClick = 'button_click';
  static const String search = 'search';
  static const String share = 'share';
  
  // E-Commerce
  static const String viewItem = 'view_item';
  static const String addToCart = 'add_to_cart';
  static const String removeFromCart = 'remove_from_cart';
  static const String beginCheckout = 'begin_checkout';
  static const String purchase = 'purchase';
  static const String refund = 'refund';
  
  // Content
  static const String contentView = 'content_view';
  static const String contentLike = 'content_like';
  static const String contentSave = 'content_save';
  static const String contentDownload = 'content_download';
  
  // User Journey
  static const String tutorialBegin = 'tutorial_begin';
  static const String tutorialComplete = 'tutorial_complete';
  static const String levelUp = 'level_up';
  static const String achievementUnlocked = 'achievement_unlocked';
  
  // Errors
  static const String error = 'error';
  static const String apiError = 'api_error';
  static const String validationError = 'validation_error';
}

/// Event parameter builders
class EventParams {
  static Map<String, dynamic> login({
    required String method,
    bool success = true,
  }) => {
    'method': method,
    'success': success,
  };
  
  static Map<String, dynamic> screenView({
    required String screenName,
    String? screenClass,
    Map<String, dynamic>? extra,
  }) => {
    'screen_name': screenName,
    if (screenClass != null) 'screen_class': screenClass,
    ...?extra,
  };
  
  static Map<String, dynamic> purchase({
    required String transactionId,
    required double value,
    required String currency,
    List<Map<String, dynamic>>? items,
  }) => {
    'transaction_id': transactionId,
    'value': value,
    'currency': currency,
    if (items != null) 'items': items,
  };
  
  static Map<String, dynamic> error({
    required String errorType,
    required String errorMessage,
    String? errorCode,
    String? screenName,
  }) => {
    'error_type': errorType,
    'error_message': errorMessage,
    if (errorCode != null) 'error_code': errorCode,
    if (screenName != null) 'screen_name': screenName,
  };
}
```

---

## ⚡ PERFORMANCE MONITORING

### APM Integration:

```dart
/// core/monitoring/performance_monitor.dart

abstract class PerformanceMonitor {
  Trace startTrace(String name);
  HttpMetric startHttpMetric(String url, HttpMethod method);
  void setAttribute(String name, String value);
  void incrementMetric(String name, [int value = 1]);
}

/// Firebase Performance implementation
class FirebasePerformanceMonitor implements PerformanceMonitor {
  late final FirebasePerformance _performance;
  
  Future<void> initialize() async {
    _performance = FirebasePerformance.instance;
    await _performance.setPerformanceCollectionEnabled(true);
  }
  
  @override
  Trace startTrace(String name) {
    return _performance.newTrace(name);
  }
  
  @override
  HttpMetric startHttpMetric(String url, HttpMethod method) {
    return _performance.newHttpMetric(url, method);
  }
  
  @override
  void setAttribute(String name, String value) {
    // Set global attribute
  }
  
  @override
  void incrementMetric(String name, [int value = 1]) {
    // Increment counter
  }
}

/// Custom trace wrapper
class AppTrace {
  final Stopwatch _stopwatch = Stopwatch();
  final String name;
  final Map<String, String> _attributes = {};
  final Map<String, int> _metrics = {};
  
  AppTrace(this.name) {
    _stopwatch.start();
  }
  
  void setAttribute(String name, String value) {
    _attributes[name] = value;
  }
  
  void incrementMetric(String name, [int value = 1]) {
    _metrics[name] = (_metrics[name] ?? 0) + value;
  }
  
  Duration stop() {
    _stopwatch.stop();
    
    // Log to performance service
    _logTrace();
    
    return _stopwatch.elapsed;
  }
  
  void _logTrace() {
    AppLogger.info(
      'Trace "$name" completed in ${_stopwatch.elapsedMilliseconds}ms',
      tag: 'Performance',
    );
    
    // Send to APM
    // ...
  }
}

/// Performance tracking mixin for screens
mixin ScreenPerformanceTracking<T extends StatefulWidget> on State<T> {
  late final AppTrace _screenTrace;
  late final DateTime _screenOpenTime;
  
  @override
  void initState() {
    super.initState();
    _screenOpenTime = DateTime.now();
    _screenTrace = AppTrace('screen_${widget.runtimeType}');
  }
  
  @override
  void dispose() {
    _screenTrace.setAttribute('duration_ms', 
      DateTime.now().difference(_screenOpenTime).inMilliseconds.toString());
    _screenTrace.stop();
    super.dispose();
  }
  
  void trackInteraction(String action) {
    _screenTrace.incrementMetric('interactions');
    _screenTrace.setAttribute('last_action', action);
  }
}
```

### Network Performance Interceptor:

```dart
/// core/network/interceptors/performance_interceptor.dart

class PerformanceInterceptor extends Interceptor {
  final PerformanceMonitor _performanceMonitor;
  
  PerformanceInterceptor(this._performanceMonitor);
  
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final metric = _performanceMonitor.startHttpMetric(
      options.uri.toString(),
      _getHttpMethod(options.method),
    );
    
    options.extra['http_metric'] = metric;
    options.extra['request_start'] = DateTime.now();
    
    metric.start();
    handler.next(options);
  }
  
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final metric = response.requestOptions.extra['http_metric'] as HttpMetric?;
    
    if (metric != null) {
      metric
        ..responseContentType = response.headers.value('content-type')
        ..responsePayloadSize = _getResponseSize(response)
        ..httpResponseCode = response.statusCode
        ..stop();
    }
    
    _logRequestDuration(response.requestOptions);
    handler.next(response);
  }
  
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final metric = err.requestOptions.extra['http_metric'] as HttpMetric?;
    
    if (metric != null) {
      metric
        ..httpResponseCode = err.response?.statusCode ?? 0
        ..stop();
    }
    
    _logRequestDuration(err.requestOptions);
    handler.next(err);
  }
  
  void _logRequestDuration(RequestOptions options) {
    final startTime = options.extra['request_start'] as DateTime?;
    if (startTime != null) {
      final duration = DateTime.now().difference(startTime);
      AppLogger.debug(
        '${options.method} ${options.path} completed in ${duration.inMilliseconds}ms',
        tag: 'Network',
      );
    }
  }
  
  HttpMethod _getHttpMethod(String method) {
    switch (method.toUpperCase()) {
      case 'GET': return HttpMethod.Get;
      case 'POST': return HttpMethod.Post;
      case 'PUT': return HttpMethod.Put;
      case 'DELETE': return HttpMethod.Delete;
      case 'PATCH': return HttpMethod.Patch;
      default: return HttpMethod.Get;
    }
  }
  
  int _getResponseSize(Response response) {
    final contentLength = response.headers.value('content-length');
    if (contentLength != null) {
      return int.tryParse(contentLength) ?? 0;
    }
    return response.data?.toString().length ?? 0;
  }
}
```

---

## 📝 STRUCTURED LOGGING

### Log Levels & Formatting:

```dart
/// core/utils/app_logger.dart

enum LogLevel { 
  verbose, 
  debug, 
  info, 
  warning, 
  error, 
  fatal,
}

@singleton
class AppLogger {
  static final AppLogger _instance = AppLogger._();
  static AppLogger get instance => _instance;
  
  AppLogger._();
  
  final List<LogOutput> _outputs = [];
  LogLevel _minLevel = LogLevel.debug;
  
  void addOutput(LogOutput output) {
    _outputs.add(output);
  }
  
  void setMinLevel(LogLevel level) {
    _minLevel = level;
  }
  
  void log(
    LogLevel level,
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
    Map<String, dynamic>? extra,
  }) {
    if (level.index < _minLevel.index) return;
    
    final logEntry = LogEntry(
      level: level,
      message: message,
      tag: tag ?? 'App',
      timestamp: DateTime.now(),
      error: error,
      stackTrace: stackTrace,
      extra: extra,
    );
    
    for (final output in _outputs) {
      output.write(logEntry);
    }
  }
  
  // Convenience methods
  static void verbose(String message, {String? tag, Map<String, dynamic>? extra}) =>
      _instance.log(LogLevel.verbose, message, tag: tag, extra: extra);
  
  static void debug(String message, {String? tag, Map<String, dynamic>? extra}) =>
      _instance.log(LogLevel.debug, message, tag: tag, extra: extra);
  
  static void info(String message, {String? tag, Map<String, dynamic>? extra}) =>
      _instance.log(LogLevel.info, message, tag: tag, extra: extra);
  
  static void warning(String message, {String? tag, Object? error, Map<String, dynamic>? extra}) =>
      _instance.log(LogLevel.warning, message, tag: tag, error: error, extra: extra);
  
  static void error(String message, {String? tag, Object? error, StackTrace? stackTrace, Map<String, dynamic>? extra}) =>
      _instance.log(LogLevel.error, message, tag: tag, error: error, stackTrace: stackTrace, extra: extra);
  
  static void fatal(String message, {String? tag, Object? error, StackTrace? stackTrace, Map<String, dynamic>? extra}) =>
      _instance.log(LogLevel.fatal, message, tag: tag, error: error, stackTrace: stackTrace, extra: extra);
}

/// Log entry model
@freezed
class LogEntry with _$LogEntry {
  const factory LogEntry({
    required LogLevel level,
    required String message,
    required String tag,
    required DateTime timestamp,
    Object? error,
    StackTrace? stackTrace,
    Map<String, dynamic>? extra,
  }) = _LogEntry;
}

/// Log output interface
abstract class LogOutput {
  void write(LogEntry entry);
}

/// Console output
class ConsoleLogOutput implements LogOutput {
  @override
  void write(LogEntry entry) {
    final emoji = _getEmoji(entry.level);
    final timestamp = entry.timestamp.toIso8601String();
    final levelName = entry.level.name.toUpperCase().padRight(7);
    
    final buffer = StringBuffer()
      ..write('$emoji [$timestamp] $levelName [${entry.tag}] ${entry.message}');
    
    if (entry.error != null) {
      buffer.write('\n   Error: ${entry.error}');
    }
    
    if (entry.stackTrace != null) {
      buffer.write('\n   Stack: ${entry.stackTrace}');
    }
    
    if (entry.extra?.isNotEmpty ?? false) {
      buffer.write('\n   Extra: ${entry.extra}');
    }
    
    debugPrint(buffer.toString());
  }
  
  String _getEmoji(LogLevel level) {
    switch (level) {
      case LogLevel.verbose: return '📝';
      case LogLevel.debug: return '🔍';
      case LogLevel.info: return 'ℹ️';
      case LogLevel.warning: return '⚠️';
      case LogLevel.error: return '❌';
      case LogLevel.fatal: return '💀';
    }
  }
}

/// Remote logging output (Datadog, CloudWatch, etc.)
class RemoteLogOutput implements LogOutput {
  final String apiEndpoint;
  final String apiKey;
  final Queue<LogEntry> _buffer = Queue();
  Timer? _flushTimer;
  
  RemoteLogOutput({required this.apiEndpoint, required this.apiKey}) {
    _flushTimer = Timer.periodic(const Duration(seconds: 30), (_) => _flush());
  }
  
  @override
  void write(LogEntry entry) {
    _buffer.add(entry);
    
    // Immediate flush for errors
    if (entry.level.index >= LogLevel.error.index) {
      _flush();
    }
    
    // Flush if buffer is large
    if (_buffer.length >= 100) {
      _flush();
    }
  }
  
  Future<void> _flush() async {
    if (_buffer.isEmpty) return;
    
    final entries = _buffer.toList();
    _buffer.clear();
    
    try {
      // Send to remote logging service
      // await _sendToRemote(entries);
    } catch (e) {
      // Re-add failed entries
      _buffer.addAll(entries);
    }
  }
}
```

---

## 🚨 ALERTING & NOTIFICATIONS

### Alert Configuration:

```dart
/// core/monitoring/alert_manager.dart

enum AlertSeverity { low, medium, high, critical }

@freezed
class Alert with _$Alert {
  const factory Alert({
    required String id,
    required String title,
    required String message,
    required AlertSeverity severity,
    required DateTime timestamp,
    Map<String, dynamic>? metadata,
  }) = _Alert;
}

abstract class AlertChannel {
  Future<void> send(Alert alert);
}

/// Slack alerting
class SlackAlertChannel implements AlertChannel {
  final String webhookUrl;
  
  SlackAlertChannel({required this.webhookUrl});
  
  @override
  Future<void> send(Alert alert) async {
    final color = _getColor(alert.severity);
    
    await http.post(
      Uri.parse(webhookUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'attachments': [{
          'color': color,
          'title': '${_getEmoji(alert.severity)} ${alert.title}',
          'text': alert.message,
          'fields': [
            {'title': 'Severity', 'value': alert.severity.name, 'short': true},
            {'title': 'Time', 'value': alert.timestamp.toIso8601String(), 'short': true},
          ],
          'footer': 'Eureka Square Mobile App',
        }],
      }),
    );
  }
  
  String _getColor(AlertSeverity severity) {
    switch (severity) {
      case AlertSeverity.low: return '#36a64f';
      case AlertSeverity.medium: return '#ffcc00';
      case AlertSeverity.high: return '#ff9900';
      case AlertSeverity.critical: return '#ff0000';
    }
  }
  
  String _getEmoji(AlertSeverity severity) {
    switch (severity) {
      case AlertSeverity.low: return '📝';
      case AlertSeverity.medium: return '⚠️';
      case AlertSeverity.high: return '🔥';
      case AlertSeverity.critical: return '🚨';
    }
  }
}

/// Alert rules
class AlertRuleEngine {
  final List<AlertRule> _rules = [];
  final List<AlertChannel> _channels = [];
  
  void addRule(AlertRule rule) => _rules.add(rule);
  void addChannel(AlertChannel channel) => _channels.add(channel);
  
  Future<void> evaluate(Map<String, dynamic> metrics) async {
    for (final rule in _rules) {
      if (rule.shouldAlert(metrics)) {
        final alert = rule.createAlert(metrics);
        await _sendAlert(alert);
      }
    }
  }
  
  Future<void> _sendAlert(Alert alert) async {
    for (final channel in _channels) {
      await channel.send(alert);
    }
  }
}

abstract class AlertRule {
  bool shouldAlert(Map<String, dynamic> metrics);
  Alert createAlert(Map<String, dynamic> metrics);
}

/// Example: High error rate rule
class HighErrorRateRule implements AlertRule {
  final double threshold;
  
  HighErrorRateRule({this.threshold = 0.05}); // 5%
  
  @override
  bool shouldAlert(Map<String, dynamic> metrics) {
    final errorRate = metrics['error_rate'] as double? ?? 0;
    return errorRate > threshold;
  }
  
  @override
  Alert createAlert(Map<String, dynamic> metrics) {
    return Alert(
      id: 'high_error_rate_${DateTime.now().millisecondsSinceEpoch}',
      title: 'High Error Rate Detected',
      message: 'Error rate is ${(metrics['error_rate'] * 100).toStringAsFixed(2)}% (threshold: ${(threshold * 100).toStringAsFixed(2)}%)',
      severity: AlertSeverity.high,
      timestamp: DateTime.now(),
      metadata: metrics,
    );
  }
}
```

---

## 📊 DASHBOARDS & METRICS

### Key Metrics to Track:

```yaml
# Metrics categories

Application Health:
  - crash_free_rate: ">99.9%"
  - anr_rate: "<0.47%"
  - app_start_time_p50: "<1.5s"
  - app_start_time_p95: "<3s"
  - memory_usage_avg: "<150MB"
  - battery_impact: "Low"

User Engagement:
  - daily_active_users: "DAU"
  - monthly_active_users: "MAU"
  - session_length_avg: "Track trend"
  - sessions_per_user: "Track trend"
  - retention_d1: ">40%"
  - retention_d7: ">20%"
  - retention_d30: ">10%"

Performance:
  - api_latency_p50: "<200ms"
  - api_latency_p95: "<500ms"
  - api_latency_p99: "<1000ms"
  - api_success_rate: ">99.9%"
  - cache_hit_rate: ">70%"
  - offline_usage_rate: "Track"

Business:
  - conversion_rate: "Track funnel"
  - revenue_per_user: "ARPU"
  - customer_lifetime_value: "CLV"
  - churn_rate: "<5%/month"

Technical:
  - build_success_rate: ">95%"
  - test_coverage: ">80%"
  - deployment_frequency: "Daily"
  - mttr: "<15min"
```

### Grafana Dashboard JSON:

```json
{
  "dashboard": {
    "title": "Eureka Square Mobile App",
    "panels": [
      {
        "title": "Crash-Free Rate",
        "type": "gauge",
        "targets": [
          {
            "expr": "crash_free_rate",
            "legendFormat": "Crash-Free %"
          }
        ],
        "thresholds": {
          "mode": "absolute",
          "steps": [
            {"color": "red", "value": 0},
            {"color": "yellow", "value": 99},
            {"color": "green", "value": 99.9}
          ]
        }
      },
      {
        "title": "API Latency (p95)",
        "type": "graph",
        "targets": [
          {
            "expr": "histogram_quantile(0.95, api_request_duration_bucket)",
            "legendFormat": "p95 Latency"
          }
        ]
      },
      {
        "title": "Active Users",
        "type": "stat",
        "targets": [
          {"expr": "daily_active_users", "legendFormat": "DAU"},
          {"expr": "monthly_active_users", "legendFormat": "MAU"}
        ]
      },
      {
        "title": "Error Rate by Type",
        "type": "piechart",
        "targets": [
          {
            "expr": "sum by (error_type) (error_count)",
            "legendFormat": "{{error_type}}"
          }
        ]
      }
    ]
  }
}
```

---

## 🔄 HEALTH CHECKS

### App Health Monitor:

```dart
/// core/monitoring/health_check.dart

@freezed
class HealthStatus with _$HealthStatus {
  const factory HealthStatus({
    required bool isHealthy,
    required Map<String, ComponentHealth> components,
    required DateTime checkedAt,
  }) = _HealthStatus;
}

@freezed
class ComponentHealth with _$ComponentHealth {
  const factory ComponentHealth({
    required String name,
    required bool isHealthy,
    String? message,
    Duration? latency,
  }) = _ComponentHealth;
}

@singleton
class HealthCheckService {
  final List<HealthCheck> _checks = [];
  
  void addCheck(HealthCheck check) => _checks.add(check);
  
  Future<HealthStatus> checkHealth() async {
    final results = <String, ComponentHealth>{};
    
    for (final check in _checks) {
      final stopwatch = Stopwatch()..start();
      
      try {
        final isHealthy = await check.check().timeout(
          const Duration(seconds: 5),
          onTimeout: () => false,
        );
        
        stopwatch.stop();
        
        results[check.name] = ComponentHealth(
          name: check.name,
          isHealthy: isHealthy,
          latency: stopwatch.elapsed,
        );
      } catch (e) {
        stopwatch.stop();
        
        results[check.name] = ComponentHealth(
          name: check.name,
          isHealthy: false,
          message: e.toString(),
          latency: stopwatch.elapsed,
        );
      }
    }
    
    return HealthStatus(
      isHealthy: results.values.every((c) => c.isHealthy),
      components: results,
      checkedAt: DateTime.now(),
    );
  }
}

abstract class HealthCheck {
  String get name;
  Future<bool> check();
}

/// API health check
class ApiHealthCheck implements HealthCheck {
  final Dio _dio;
  
  ApiHealthCheck(this._dio);
  
  @override
  String get name => 'API';
  
  @override
  Future<bool> check() async {
    try {
      final response = await _dio.get('/health');
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}

/// Database health check
class DatabaseHealthCheck implements HealthCheck {
  final AppDatabase _database;
  
  DatabaseHealthCheck(this._database);
  
  @override
  String get name => 'Database';
  
  @override
  Future<bool> check() async {
    try {
      await _database.customSelect('SELECT 1').get();
      return true;
    } catch (_) {
      return false;
    }
  }
}

/// Network connectivity check
class NetworkHealthCheck implements HealthCheck {
  @override
  String get name => 'Network';
  
  @override
  Future<bool> check() async {
    return await InternetConnectionChecker().hasConnection;
  }
}
```

---

**CONTINUE TO:** `07_ADVANCED_FEATURES.md` for deep linking, i18n, push notifications, and background tasks.
