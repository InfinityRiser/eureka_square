import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import 'failures.dart';

/// Global error handler for catching and reporting errors
class GlobalErrorHandler {
  static final GlobalErrorHandler _instance = GlobalErrorHandler._internal();
  factory GlobalErrorHandler() => _instance;
  GlobalErrorHandler._internal();

  bool _initialized = false;

  /// Initialize the global error handler
  Future<void> initialize() async {
    if (_initialized) return;

    // Catch Flutter framework errors
    FlutterError.onError = (FlutterErrorDetails details) {
      _handleFlutterError(details);
    };

    // Catch async errors
    PlatformDispatcher.instance.onError = (error, stack) {
      _handleAsyncError(error, stack);
      return true;
    };

    // Initialize Crashlytics in production
    if (kReleaseMode) {
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
    }

    _initialized = true;
    debugPrint('✅ Global error handler initialized');
  }

  /// Handle Flutter framework errors
  void _handleFlutterError(FlutterErrorDetails details) {
    // Log to console in debug mode
    if (kDebugMode) {
      FlutterError.dumpErrorToConsole(details);
    }

    // Report to Crashlytics in release mode
    if (kReleaseMode) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    }

    // Log error details
    _logError('Flutter Error', details.exception, details.stack, details.context?.toString());
  }

  /// Handle async errors (outside Flutter framework)
  void _handleAsyncError(Object error, StackTrace stack) {
    // Log to console in debug mode
    if (kDebugMode) {
      debugPrint('❌ Async Error: $error');
      debugPrint('Stack trace: $stack');
    }

    // Report to Crashlytics in release mode
    if (kReleaseMode) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    }

    // Log error details
    _logError('Async Error', error, stack);
  }

  /// Handle errors from use cases/repositories
  void handleFailure(Failure failure, {String? context, bool fatal = false}) {
    // Log to console
    if (kDebugMode) {
      debugPrint('❌ Failure: ${failure.userMessage}');
      if (failure.originalError != null) {
        debugPrint('Original error: ${failure.originalError}');
      }
      if (failure.stackTrace != null) {
        debugPrint('Stack trace: ${failure.stackTrace}');
      }
    }

    // Report non-validation errors to Crashlytics
    if (kReleaseMode && failure is! ValidationFailure) {
      FirebaseCrashlytics.instance.recordError(
        failure.originalError ?? failure,
        failure.stackTrace,
        reason: failure.message,
        fatal: fatal,
      );
    }

    // Log error
    _logError(
      'Failure - ${failure.runtimeType}',
      failure.originalError ?? failure,
      failure.stackTrace,
      context,
    );
  }

  /// Log error details
  void _logError(String type, Object error, StackTrace? stack, [String? context]) {
    final timestamp = DateTime.now().toIso8601String();
    final logMessage =
        '''
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
⚠️  ERROR REPORT
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Time: $timestamp
Type: $type
${context != null ? 'Context: $context' : ''}
Error: $error
${stack != null ? 'Stack: $stack' : ''}
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
''';

    if (kDebugMode) {
      debugPrint(logMessage);
    }

    // In production, you might want to send this to a logging service
    // like Datadog, Sentry, or custom logging backend
  }

  /// Report error to Crashlytics manually
  Future<void> reportError(
    dynamic error,
    StackTrace? stack, {
    String? reason,
    Map<String, dynamic>? customData,
    bool fatal = false,
  }) async {
    // Set custom keys if provided
    if (customData != null) {
      for (final entry in customData.entries) {
        await FirebaseCrashlytics.instance.setCustomKey(entry.key, entry.value);
      }
    }

    // Record error
    await FirebaseCrashlytics.instance.recordError(error, stack, reason: reason, fatal: fatal);

    // Log locally
    _logError('Manual Report', error, stack, reason);
  }

  /// Set user identifier for crash reports
  Future<void> setUser(String userId) async {
    await FirebaseCrashlytics.instance.setUserIdentifier(userId);
  }

  /// Set custom key for crash reports
  Future<void> setCustomKey(String key, dynamic value) async {
    await FirebaseCrashlytics.instance.setCustomKey(key, value);
  }

  /// Log a message to Crashlytics
  void log(String message) {
    FirebaseCrashlytics.instance.log(message);
    if (kDebugMode) {
      debugPrint('📝 Log: $message');
    }
  }
}

/// Extension to easily handle errors in async operations
extension ErrorHandling<T> on Future<T> {
  /// Catch errors and convert to failures
  Future<T> handleError(Failure Function(Object error) onError) {
    return then(
      (value) => value,
      onError: (error, stack) {
        final failure = onError(error);
        GlobalErrorHandler().handleFailure(failure);
        throw failure;
      },
    );
  }
}
