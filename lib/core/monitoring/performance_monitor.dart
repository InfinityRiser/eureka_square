import 'dart:async';

import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter/foundation.dart';

/// Performance monitoring service
class PerformanceMonitor {
  static final PerformanceMonitor _instance = PerformanceMonitor._internal();
  factory PerformanceMonitor() => _instance;
  PerformanceMonitor._internal();

  final Map<String, Stopwatch> _localTimers = {};
  final Map<String, Trace> _firebaseTraces = {};
  bool _initialized = false;

  /// Initialize performance monitoring
  Future<void> initialize() async {
    if (_initialized) return;

    // Enable performance monitoring in release mode
    if (kReleaseMode) {
      await FirebasePerformance.instance.setPerformanceCollectionEnabled(true);
    }

    _initialized = true;
    debugPrint('📊 Performance monitoring initialized');
  }

  /// Start a performance trace
  Future<void> startTrace(String name) async {
    // Local timer for debug mode
    _localTimers[name] = Stopwatch()..start();

    // Firebase trace for production
    if (kReleaseMode) {
      try {
        final trace = FirebasePerformance.instance.newTrace(name);
        await trace.start();
        _firebaseTraces[name] = trace;
      } catch (e) {
        debugPrint('Failed to start Firebase trace: $e');
      }
    }

    if (kDebugMode) {
      debugPrint('⏱️ Started trace: $name');
    }
  }

  /// Stop a performance trace
  Future<void> stopTrace(String name) async {
    // Stop local timer
    final timer = _localTimers.remove(name);
    if (timer != null) {
      timer.stop();
      if (kDebugMode) {
        debugPrint('⏱️ Stopped trace: $name (${timer.elapsedMilliseconds}ms)');
      }
    }

    // Stop Firebase trace
    if (kReleaseMode) {
      try {
        final trace = _firebaseTraces.remove(name);
        await trace?.stop();
      } catch (e) {
        debugPrint('Failed to stop Firebase trace: $e');
      }
    }
  }

  /// Add metric to trace
  Future<void> setMetric(String traceName, String metricName, int value) async {
    if (kReleaseMode) {
      try {
        final trace = _firebaseTraces[traceName];
        trace?.setMetric(metricName, value);
      } catch (e) {
        debugPrint('Failed to set metric: $e');
      }
    }

    if (kDebugMode) {
      debugPrint('📊 Metric - $traceName.$metricName: $value');
    }
  }

  /// Increment metric
  Future<void> incrementMetric(String traceName, String metricName) async {
    if (kReleaseMode) {
      try {
        final trace = _firebaseTraces[traceName];
        trace?.incrementMetric(metricName, 1);
      } catch (e) {
        debugPrint('Failed to increment metric: $e');
      }
    }
  }

  /// Add attribute to trace
  Future<void> setAttribute(String traceName, String attribute, String value) async {
    if (kReleaseMode) {
      try {
        final trace = _firebaseTraces[traceName];
        trace?.putAttribute(attribute, value);
      } catch (e) {
        debugPrint('Failed to set attribute: $e');
      }
    }
  }

  /// Measure operation duration
  Future<T> measure<T>(String name, Future<T> Function() operation) async {
    await startTrace(name);
    try {
      final result = await operation();
      await stopTrace(name);
      return result;
    } catch (e) {
      await stopTrace(name);
      rethrow;
    }
  }

  /// Measure synchronous operation
  T measureSync<T>(String name, T Function() operation) {
    final timer = Stopwatch()..start();
    try {
      final result = operation();
      timer.stop();

      if (kDebugMode) {
        debugPrint('⏱️ $name: ${timer.elapsedMilliseconds}ms');
      }

      return result;
    } catch (e) {
      timer.stop();
      rethrow;
    }
  }

  /// Monitor network request
  Future<HttpMetric?> startHttpMetric(String url, HttpMethod method) async {
    if (kReleaseMode) {
      try {
        final metric = FirebasePerformance.instance.newHttpMetric(url, method);
        await metric.start();
        return metric;
      } catch (e) {
        debugPrint('Failed to start HTTP metric: $e');
        return null;
      }
    }
    return null;
  }

  /// Stop network request monitoring
  Future<void> stopHttpMetric(
    HttpMetric? metric, {
    int? statusCode,
    int? requestPayloadSize,
    int? responsePayloadSize,
    String? responseContentType,
  }) async {
    if (metric == null) return;

    try {
      if (statusCode != null) {
        metric.httpResponseCode = statusCode;
      }
      if (requestPayloadSize != null) {
        metric.requestPayloadSize = requestPayloadSize;
      }
      if (responsePayloadSize != null) {
        metric.responsePayloadSize = responsePayloadSize;
      }
      if (responseContentType != null) {
        metric.responseContentType = responseContentType;
      }
      await metric.stop();
    } catch (e) {
      debugPrint('Failed to stop HTTP metric: $e');
    }
  }

  /// Get elapsed time for a trace (debug only)
  int? getElapsedTime(String name) {
    return _localTimers[name]?.elapsedMilliseconds;
  }
}

/// Extension for easy performance monitoring
extension PerformanceMonitoring<T> on Future<T> {
  /// Monitor this future's execution time
  Future<T> monitor(String traceName) {
    return PerformanceMonitor().measure(traceName, () => this);
  }
}

/// Common trace names
class TraceNames {
  static const appStart = 'app_start';
  static const login = 'user_login';
  static const register = 'user_register';
  static const loadHome = 'load_home';
  static const loadProfile = 'load_profile';
  static const apiCall = 'api_call';
  static const databaseQuery = 'database_query';
  static const imageLoad = 'image_load';
}

/// Performance metrics
class PerformanceMetrics {
  static const duration = 'duration_ms';
  static const itemCount = 'item_count';
  static const cacheHit = 'cache_hit';
  static const cacheMiss = 'cache_miss';
  static const retryCount = 'retry_count';
  static const errorCount = 'error_count';
}
