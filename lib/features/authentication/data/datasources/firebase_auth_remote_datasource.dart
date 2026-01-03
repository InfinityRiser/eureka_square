import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;

import '../../domain/entities/user.dart';
import '../services/firebase_auth_service.dart';
import 'auth_remote_datasource.dart';

/// Firebase implementation of AuthRemoteDataSource
class FirebaseAuthRemoteDataSource implements AuthRemoteDataSource {
  final FirebaseAuthService _authService;

  FirebaseAuthRemoteDataSource({required FirebaseAuthService authService})
    : _authService = authService;

  @override
  Future<AuthResponse> login({required String email, required String password}) async {
    final firebaseUser = await _authService.signInWithEmailPassword(
      email: email,
      password: password,
    );

    if (firebaseUser == null) {
      throw Exception('Sign in failed - no user returned');
    }

    return AuthResponse(
      user: _mapFirebaseUser(firebaseUser),
      accessToken: await firebaseUser.getIdToken() ?? '',
      refreshToken: await firebaseUser.getIdToken(true),
    );
  }

  @override
  Future<AuthResponse> register({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final firebaseUser = await _authService.createAccountWithEmailPassword(
      email: email,
      password: password,
      displayName: displayName,
    );

    if (firebaseUser == null) {
      throw Exception('Registration failed - no user returned');
    }

    return AuthResponse(
      user: _mapFirebaseUser(firebaseUser),
      accessToken: await firebaseUser.getIdToken() ?? '',
      refreshToken: await firebaseUser.getIdToken(true),
    );
  }

  @override
  Future<void> logout() => _authService.signOut();

  @override
  Future<User> getCurrentUser() async {
    final firebaseUser = _authService.currentUser;
    if (firebaseUser == null) {
      throw Exception('No user signed in');
    }
    return _mapFirebaseUser(firebaseUser);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) => _authService.sendPasswordResetEmail(email);

  @override
  Future<void> verifyEmail(String token) async {
    // Firebase handles this differently
    await _authService.currentUser?.sendEmailVerification();
  }

  @override
  Future<String> refreshToken(String refreshToken) async {
    final firebaseUser = _authService.currentUser;
    if (firebaseUser == null) {
      throw Exception('No user signed in');
    }
    return await firebaseUser.getIdToken(true) ?? '';
  }

  @override
  Future<User> updateProfile({String? displayName, String? photoUrl}) async {
    if (displayName != null) {
      await _authService.updateDisplayName(displayName);
    }
    if (photoUrl != null) {
      await _authService.updatePhotoURL(photoUrl);
    }
    final firebaseUser = _authService.currentUser;
    if (firebaseUser == null) {
      throw Exception('No user signed in');
    }
    return _mapFirebaseUser(firebaseUser);
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    // Re-authenticate first
    final user = _authService.currentUser;
    if (user?.email != null) {
      final credential = firebase_auth.EmailAuthProvider.credential(
        email: user!.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    }
  }

  @override
  Future<void> deleteAccount() => _authService.deleteAccount();

  // ═══════════════════════════════════════════════════════════
  // SOCIAL AUTHENTICATION
  // ═══════════════════════════════════════════════════════════

  @override
  Future<AuthResponse?> signInWithGoogle() async {
    final firebaseUser = await _authService.signInWithGoogle();
    if (firebaseUser == null) return null;

    return AuthResponse(
      user: _mapFirebaseUser(firebaseUser),
      accessToken: await firebaseUser.getIdToken() ?? '',
      refreshToken: await firebaseUser.getIdToken(true),
    );
  }

  @override
  Future<AuthResponse?> signInWithApple() async {
    final firebaseUser = await _authService.signInWithApple();
    if (firebaseUser == null) return null;

    return AuthResponse(
      user: _mapFirebaseUser(firebaseUser),
      accessToken: await firebaseUser.getIdToken() ?? '',
      refreshToken: await firebaseUser.getIdToken(true),
    );
  }

  @override
  Future<AuthResponse?> linkGoogleAccount() async {
    final firebaseUser = await _authService.linkGoogleAccount();
    if (firebaseUser == null) return null;

    return AuthResponse(
      user: _mapFirebaseUser(firebaseUser),
      accessToken: await firebaseUser.getIdToken() ?? '',
      refreshToken: await firebaseUser.getIdToken(true),
    );
  }

  @override
  Future<AuthResponse?> linkAppleAccount() async {
    final firebaseUser = await _authService.linkAppleAccount();
    if (firebaseUser == null) return null;

    return AuthResponse(
      user: _mapFirebaseUser(firebaseUser),
      accessToken: await firebaseUser.getIdToken() ?? '',
      refreshToken: await firebaseUser.getIdToken(true),
    );
  }

  @override
  Future<void> unlinkProvider(AuthProvider provider) async {
    String providerId;
    switch (provider) {
      case AuthProvider.google:
        providerId = 'google.com';
        break;
      case AuthProvider.apple:
        providerId = 'apple.com';
        break;
      case AuthProvider.phone:
        providerId = 'phone';
        break;
      default:
        throw Exception('Unsupported provider: $provider');
    }
    await _authService.unlinkProvider(providerId);
  }

  // Helper to map Firebase User to domain User
  User _mapFirebaseUser(firebase_auth.User firebaseUser) {
    final linkedProviders = firebaseUser.providerData
        .map((info) => _mapProviderIdToAuthProvider(info.providerId))
        .whereType<AuthProvider>()
        .toList();

    final primaryProvider = linkedProviders.isNotEmpty
        ? linkedProviders.first
        : AuthProvider.anonymous;

    return User(
      id: firebaseUser.uid,
      email: firebaseUser.email ?? '',
      displayName: firebaseUser.displayName,
      photoUrl: firebaseUser.photoURL,
      phoneNumber: firebaseUser.phoneNumber,
      isEmailVerified: firebaseUser.emailVerified,
      primaryProvider: primaryProvider,
      linkedProviders: linkedProviders,
      createdAt: firebaseUser.metadata.creationTime,
      lastLoginAt: firebaseUser.metadata.lastSignInTime,
    );
  }

  AuthProvider? _mapProviderIdToAuthProvider(String providerId) {
    switch (providerId) {
      case 'google.com':
        return AuthProvider.google;
      case 'apple.com':
        return AuthProvider.apple;
      case 'password':
        return AuthProvider.email;
      case 'phone':
        return AuthProvider.phone;
      default:
        return null;
    }
  }
}
