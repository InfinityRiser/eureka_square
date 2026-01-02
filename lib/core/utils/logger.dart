import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import '../config/environment.dart';

/// Log levels for the application
enum LogLevel {
  debug,
  info,
  warning,
  error,
}

/// Application logger with environment-aware logging
class AppLogger {
  AppLogger._();

  static final AppLogger _instance = AppLogger._();
  static AppLogger get instance => _instance;

  /// Log a debug message
  static void debug(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.debug, message, tag: tag, error: error, stackTrace: stackTrace);
  }

  /// Log an info message
  static void info(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.info, message, tag: tag, error: error, stackTrace: stackTrace);
  }

  /// Log a warning message
  static void warning(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.warning, message, tag: tag, error: error, stackTrace: stackTrace);
  }

  /// Log an error message
  static void error(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.error, message, tag: tag, error: error, stackTrace: stackTrace);
  }

  /// Internal log method
  static void _log(
    LogLevel level,
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!AppEnvironment.enableLogging && level != LogLevel.error) {
      return;
    }

    final timestamp = DateTime.now().toIso8601String();
    final logTag = tag ?? 'EurekaSquare';
    final levelEmoji = _getLevelEmoji(level);
    final levelName = level.name.toUpperCase();

    final formattedMessage = '[$timestamp] $levelEmoji $levelName [$logTag]: $message';

    if (kDebugMode) {
      developer.log(
        formattedMessage,
        name: logTag,
        error: error,
        stackTrace: stackTrace,
        level: _getLogLevelValue(level),
      );
    }

    // In production, send errors to crash reporting service
    if (level == LogLevel.error && AppEnvironment.enableCrashlytics) {
      _sendToCrashlytics(message, error, stackTrace);
    }
  }

  /// Get emoji for log level
  static String _getLevelEmoji(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return '🔍';
      case LogLevel.info:
        return 'ℹ️';
      case LogLevel.warning:
        return '⚠️';
      case LogLevel.error:
        return '❌';
    }
  }

  /// Get numeric value for log level
  static int _getLogLevelValue(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return 500;
      case LogLevel.info:
        return 800;
      case LogLevel.warning:
        return 900;
      case LogLevel.error:
        return 1000;
    }
  }

  /// Send error to crashlytics (placeholder)
  static void _sendToCrashlytics(String message, Object? error, StackTrace? stackTrace) {
    // TODO: Implement Firebase Crashlytics integration
    // FirebaseCrashlytics.instance.recordError(error, stackTrace, reason: message);
  }
}

/// Extension for convenient logging on any object
extension LoggerExtension on Object {
  void logDebug(String message, {String? tag}) {
    AppLogger.debug(message, tag: tag ?? runtimeType.toString());
  }

  void logInfo(String message, {String? tag}) {
    AppLogger.info(message, tag: tag ?? runtimeType.toString());
  }

  void logWarning(String message, {String? tag}) {
    AppLogger.warning(message, tag: tag ?? runtimeType.toString());
  }

  void logError(String message, {Object? error, StackTrace? stackTrace, String? tag}) {
    AppLogger.error(
      message,
      tag: tag ?? runtimeType.toString(),
      error: error,
      stackTrace: stackTrace,
    );
  }
}
