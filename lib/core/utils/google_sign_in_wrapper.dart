import 'dart:async';

import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/utils/logger.dart';

/// Google Sign-In wrapper for version 7.x API
/// Uses the new initialize() and authenticate() pattern
class GoogleSignInWrapper {
  static final GoogleSignIn _instance = GoogleSignIn.instance;
  static bool _initialized = false;
  static GoogleSignInAccount? _currentUser;
  static final _userController = StreamController<GoogleSignInAccount?>.broadcast();

  /// Initialize Google Sign-In (call once at app startup)
  static Future<void> initialize({String? clientId, String? serverClientId}) async {
    if (_initialized) return;

    try {
      await _instance.initialize(clientId: clientId, serverClientId: serverClientId);

      // Listen to authentication events and broadcast them
      _instance.authenticationEvents.listen((event) {
        _currentUser = switch (event) {
          GoogleSignInAuthenticationEventSignIn() => event.user,
          GoogleSignInAuthenticationEventSignOut() => null,
        };
        _userController.add(_currentUser);
        AppLogger.info('Google auth event: ${_currentUser?.email ?? "signed out"}');
      });

      // Try silent sign-in
      await _instance.attemptLightweightAuthentication();

      _initialized = true;
      AppLogger.info('Google Sign-In initialized');
    } catch (e) {
      AppLogger.error('Failed to initialize Google Sign-In', error: e);
      _initialized = true; // Mark as initialized even on error to prevent retry loops
    }
  }

  /// Sign in with Google (interactive)
  static Future<GoogleSignInAccount?> signIn() async {
    try {
      if (!_initialized) {
        await initialize();
      }

      AppLogger.info('Starting Google Sign-In authentication');

      // Check if platform supports authenticate
      if (!_instance.supportsAuthenticate()) {
        AppLogger.warning('Platform does not support authenticate()');
        return null;
      }

      // Create a completer to wait for the auth event
      final completer = Completer<GoogleSignInAccount?>();
      StreamSubscription? subscription;

      // Listen for auth event with timeout
      subscription = _userController.stream
          .timeout(
            const Duration(seconds: 30),
            onTimeout: (sink) {
              AppLogger.warning('Google Sign-In timed out');
              sink.add(null);
            },
          )
          .listen((user) {
            if (!completer.isCompleted) {
              completer.complete(user);
              subscription?.cancel();
            }
          });

      // Trigger authentication
      await _instance.authenticate();

      // Wait for the auth event
      final user = await completer.future;

      if (user != null) {
        AppLogger.info('Google Sign-In successful: ${user.email}');
      } else {
        AppLogger.info('Google Sign-In cancelled or failed');
      }

      return user;
    } catch (e) {
      AppLogger.error('Google Sign-In failed', error: e);
      // Don't rethrow - return null to indicate cancellation/failure
      return null;
    }
  }

  /// Sign out
  static Future<void> signOut() async {
    try {
      await _instance.signOut();
      _currentUser = null;
      AppLogger.info('Google sign-out successful');
    } catch (e) {
      AppLogger.error('Google sign-out failed', error: e);
      rethrow;
    }
  }

  /// Disconnect
  static Future<void> disconnect() async {
    try {
      await _instance.disconnect();
      _currentUser = null;
      AppLogger.info('Google disconnect successful');
    } catch (e) {
      AppLogger.error('Google disconnect failed', error: e);
      rethrow;
    }
  }

  /// Get current user
  static GoogleSignInAccount? get currentUser => _currentUser;
}
