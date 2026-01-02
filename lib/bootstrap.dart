import 'dart:async';
import 'dart:isolate';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/error/global_error_handler.dart';
import 'core/monitoring/performance_monitor.dart';
import 'core/security/security_service.dart';
import 'firebase_options.dart';

/// Bootstrap the application with comprehensive error handling,
/// security checks, and performance monitoring
void bootstrap() {
  // Run app in error zone with proper async handling
  runZonedGuarded(
    () async {
      // IMPORTANT: Initialize bindings in the same zone as runApp
      WidgetsFlutterBinding.ensureInitialized();

      // Start app initialization trace
      await PerformanceMonitor().initialize();
      await PerformanceMonitor().startTrace('app_initialization');

      try {
        // Initialize Firebase
        await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

        if (kDebugMode) {
          debugPrint('🔥 Firebase initialized successfully');
        }

        // Initialize global error handler
        await GlobalErrorHandler().initialize();

        // Initialize security service
        await SecurityService().initialize();

        // Check device security
        final security = SecurityService();
        if (!security.isDeviceSecure && kReleaseMode) {
          debugPrint('⚠️ Security warning: ${security.securityIssue}');
          // In production, you might want to show a warning dialog
          // or restrict certain features
        }

        // Initialize Crashlytics
        FlutterError.onError = (errorDetails) {
          // Send to Crashlytics
          FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);

          // Also show in console during development
          if (kDebugMode) {
            FlutterError.presentError(errorDetails);
            debugPrint('🔴 Flutter Error: ${errorDetails.exception}');
            debugPrint('📍 Stack Trace:\n${errorDetails.stack}');
          }
        };

        // Handle platform dispatcher errors (from platform channels)
        PlatformDispatcher.instance.onError = (error, stack) {
          // Send to Crashlytics
          FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);

          if (kDebugMode) {
            debugPrint('🔴 Platform Error: $error');
            debugPrint('📍 Stack Trace:\n$stack');
          }

          return true; // Handled
        };

        // Handle isolate errors
        Isolate.current.addErrorListener(
          RawReceivePort((pair) async {
            final List<dynamic> errorAndStacktrace = pair;
            await FirebaseCrashlytics.instance.recordError(
              errorAndStacktrace.first,
              errorAndStacktrace.last,
              fatal: true,
            );

            if (kDebugMode) {
              debugPrint('🔴 Isolate Error: ${errorAndStacktrace.first}');
              debugPrint('📍 Stack Trace:\n${errorAndStacktrace.last}');
            }
          }).sendPort,
        );

        // Stop app initialization trace
        await PerformanceMonitor().stopTrace('app_initialization');

        // Log successful initialization
        if (kDebugMode) {
          debugPrint('✅ App initialization complete');
          debugPrint('🔐 Device secure: ${security.isDeviceSecure}');
        }

        // Run the app
        runApp(const ProviderScope(child: EurekaSquareApp()));
      } catch (e, stack) {
        debugPrint('❌ Failed to initialize app: $e');
        debugPrint('Stack: $stack');

        // Stop trace on error
        await PerformanceMonitor().stopTrace('app_initialization');

        // Report error
        await GlobalErrorHandler().reportError(
          e,
          stack,
          reason: 'App initialization failed',
          fatal: true,
        );

        rethrow;
      }
    },
    (error, stackTrace) {
      // Handle errors from outside Flutter framework
      FirebaseCrashlytics.instance.recordError(error, stackTrace, fatal: true);

      if (kDebugMode) {
        debugPrint('🔴 Zone Error: $error');
        debugPrint('📍 Stack Trace:\n$stackTrace');
      }
    },
  );
}
