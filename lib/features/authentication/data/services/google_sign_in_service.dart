import 'dart:async';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/utils/logger.dart';

part 'google_sign_in_service.g.dart';

/// Google Sign-In Service for 7.x API
class GoogleSignInService {
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  bool _initialized = false;
  GoogleSignInAccount? _currentUser;

  /// Initialize (call once)
  Future<void> initialize({String? clientId, String? serverClientId}) async {
    if (_initialized) return;

    await _googleSignIn.initialize(clientId: clientId, serverClientId: serverClientId);

    // Listen to events
    _googleSignIn.authenticationEvents.listen((event) {
      _currentUser = switch (event) {
        GoogleSignInAuthenticationEventSignIn() => event.user,
        GoogleSignInAuthenticationEventSignOut() => null,
      };
    });

    // Try silent sign-in
    await _googleSignIn.attemptLightweightAuthentication();
    _initialized = true;
  }

  /// Sign in
  Future<GoogleSignInAccount?> signIn() async {
    try {
      if (!_initialized) await initialize();

      AppLogger.info('Starting Google Sign-In');

      if (_googleSignIn.supportsAuthenticate()) {
        await _googleSignIn.authenticate();
        return _currentUser;
      }
      return null;
    } catch (e) {
      AppLogger.error('Google Sign-In failed', error: e);
      rethrow;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    _currentUser = null;
  }

  /// Disconnect
  Future<void> disconnect() async {
    await _googleSignIn.disconnect();
    _currentUser = null;
  }

  GoogleSignInAccount? get currentUser => _currentUser;
}

/// Provider
@riverpod
GoogleSignInService googleSignInService(Ref ref) {
  return GoogleSignInService();
}
