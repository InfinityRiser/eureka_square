import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../../core/utils/google_sign_in_wrapper.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/utils/snackbar_service.dart';

part 'firebase_auth_service.g.dart';

/// Firebase Authentication Service
/// Handles all authentication methods: Email, Phone, Google, Apple
class FirebaseAuthService {
  final FirebaseAuth _firebaseAuth;

  FirebaseAuthService({FirebaseAuth? firebaseAuth})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  /// Current user stream
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  /// Current user
  User? get currentUser => _firebaseAuth.currentUser;

  /// Is user signed in
  bool get isSignedIn => currentUser != null;

  // ═══════════════════════════════════════════════════════════
  // EMAIL & PASSWORD AUTHENTICATION
  // ═══════════════════════════════════════════════════════════

  /// Sign in with email and password
  Future<User?> signInWithEmailPassword({required String email, required String password}) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      AppLogger.info('User signed in: ${credential.user?.email}');
      return credential.user;
    } on FirebaseAuthException catch (e) {
      AppLogger.error('Sign in error', error: e);
      _handleAuthException(e);
      rethrow;
    }
  }

  /// Create account with email and password
  Future<User?> createAccountWithEmailPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Update display name if provided
      if (displayName != null && credential.user != null) {
        await credential.user!.updateDisplayName(displayName);
        await credential.user!.reload();
      }

      AppLogger.info('Account created: ${credential.user?.email}');
      return _firebaseAuth.currentUser;
    } on FirebaseAuthException catch (e) {
      AppLogger.error('Create account error', error: e);
      _handleAuthException(e);
      rethrow;
    }
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
      AppLogger.info('Password reset email sent to: $email');
      SnackBarService.showSuccess('Password reset email sent!');
    } on FirebaseAuthException catch (e) {
      AppLogger.error('Password reset error', error: e);
      _handleAuthException(e);
      rethrow;
    }
  }

  /// Send email verification
  Future<void> sendEmailVerification() async {
    try {
      final user = currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
        AppLogger.info('Verification email sent to: ${user.email}');
        SnackBarService.showSuccess('Verification email sent!');
      }
    } on FirebaseAuthException catch (e) {
      AppLogger.error('Email verification error', error: e);
      _handleAuthException(e);
      rethrow;
    }
  }

  // ═══════════════════════════════════════════════════════════
  // PHONE AUTHENTICATION (OTP)
  // ═══════════════════════════════════════════════════════════

  String? _verificationId;
  int? _resendToken;

  /// Send OTP to phone number
  Future<void> sendOTP({
    required String phoneNumber,
    required Function(String verificationId) codeSent,
    required Function(FirebaseAuthException error) verificationFailed,
    Function(PhoneAuthCredential credential)? verificationCompleted,
    Function(String verificationId)? codeAutoRetrievalTimeout,
    Duration timeout = const Duration(seconds: 60),
  }) async {
    try {
      await _firebaseAuth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: timeout,

        // Auto-retrieval on Android (when SMS is received automatically)
        verificationCompleted: (PhoneAuthCredential credential) async {
          AppLogger.info('Phone verification completed automatically');
          if (verificationCompleted != null) {
            verificationCompleted(credential);
          } else {
            // Auto sign-in if no callback provided
            await _firebaseAuth.signInWithCredential(credential);
          }
        },

        // Verification failed
        verificationFailed: (FirebaseAuthException e) {
          AppLogger.error('Phone verification failed', error: e);
          _handleAuthException(e);
          verificationFailed(e);
        },

        // Code sent successfully
        codeSent: (String verificationId, int? resendToken) {
          AppLogger.info('OTP sent to: $phoneNumber');
          _verificationId = verificationId;
          _resendToken = resendToken;
          SnackBarService.showSuccess('OTP sent to $phoneNumber');
          codeSent(verificationId);
        },

        // Auto-retrieval timeout
        codeAutoRetrievalTimeout: (String verificationId) {
          AppLogger.info('Code auto-retrieval timeout');
          _verificationId = verificationId;
          if (codeAutoRetrievalTimeout != null) {
            codeAutoRetrievalTimeout(verificationId);
          }
        },

        // For resending OTP
        forceResendingToken: _resendToken,
      );
    } catch (e) {
      AppLogger.error('Send OTP error', error: e);
      rethrow;
    }
  }

  /// Verify OTP and sign in
  Future<User?> verifyOTP({required String verificationId, required String otp}) async {
    try {
      final credential = PhoneAuthProvider.credential(verificationId: verificationId, smsCode: otp);

      final userCredential = await _firebaseAuth.signInWithCredential(credential);
      AppLogger.info('User signed in with phone: ${userCredential.user?.phoneNumber}');

      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      AppLogger.error('OTP verification error', error: e);
      _handleAuthException(e);
      rethrow;
    }
  }

  /// Resend OTP
  Future<void> resendOTP({
    required String phoneNumber,
    required Function(String verificationId) codeSent,
    required Function(FirebaseAuthException error) verificationFailed,
  }) async {
    AppLogger.info('Resending OTP to: $phoneNumber');
    return sendOTP(
      phoneNumber: phoneNumber,
      codeSent: codeSent,
      verificationFailed: verificationFailed,
    );
  }

  // ═══════════════════════════════════════════════════════════
  // GOOGLE SIGN-IN
  // ═══════════════════════════════════════════════════════════

  /// Sign in with Google
  /// Requires: OAuth client ID configuration in Firebase Console
  /// iOS: GoogleService-Info.plist with REVERSED_CLIENT_ID
  /// Android: google-services.json configuration
  Future<User?> signInWithGoogle() async {
    try {
      AppLogger.info('Starting Google Sign-In flow');

      // Use simple wrapper
      final GoogleSignInAccount? googleUser = await GoogleSignInWrapper.signIn();

      // User cancelled the sign-in
      if (googleUser == null) {
        AppLogger.info('Google Sign-In cancelled by user');
        SnackBarService.showInfo('Sign-in cancelled');
        return null;
      }

      AppLogger.info('Google user obtained: ${googleUser.email}');

      // Obtain the auth details - in 7.x only idToken is available
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final idToken = googleAuth.idToken;

      if (idToken == null) {
        throw Exception('Failed to obtain Google ID token');
      }

      // Create Firebase credential - idToken is sufficient for Google Sign-In
      final credential = GoogleAuthProvider.credential(idToken: idToken);

      // Sign in to Firebase with the Google credential
      final userCredential = await _firebaseAuth.signInWithCredential(credential);

      AppLogger.info('Google Sign-In successful: ${userCredential.user?.email}');
      SnackBarService.showSuccess('Signed in with Google!');

      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      AppLogger.error('Google sign-in Firebase error', error: e);
      _handleAuthException(e);
      rethrow;
    } catch (e) {
      AppLogger.error('Google sign-in error', error: e);
      SnackBarService.showError('Google sign-in failed');
      rethrow;
    }
  }

  /// Link Google account to existing user
  Future<User?> linkGoogleAccount() async {
    try {
      if (currentUser == null) {
        throw Exception('No user is currently signed in');
      }

      AppLogger.info('Linking Google account to existing user');

      final GoogleSignInAccount? googleUser = await GoogleSignInWrapper.signIn();

      if (googleUser == null) {
        AppLogger.info('Google account linking cancelled');
        return null;
      }

      // In 7.x only idToken is available
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final idToken = googleAuth.idToken;

      if (idToken == null) {
        throw Exception('Failed to obtain Google ID token');
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);

      final userCredential = await currentUser!.linkWithCredential(credential);

      AppLogger.info('Google account linked successfully');
      SnackBarService.showSuccess('Google account linked!');

      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      AppLogger.error('Link Google account error', error: e);
      _handleAuthException(e);
      rethrow;
    } catch (e) {
      AppLogger.error('Link Google account error', error: e);
      SnackBarService.showError('Failed to link Google account');
      rethrow;
    }
  }

  // ═══════════════════════════════════════════════════════════
  // APPLE SIGN-IN
  // ═══════════════════════════════════════════════════════════

  /// Sign in with Apple
  /// Requires: Apple Developer account setup and Sign In with Apple capability enabled
  /// iOS: Capability "Sign In with Apple" in Xcode
  /// Android: Service ID configuration in Apple Developer Portal
  Future<User?> signInWithApple() async {
    try {
      AppLogger.info('Starting Apple Sign-In flow');

      // Check if platform supports Apple Sign-In
      if (!await SignInWithApple.isAvailable()) {
        SnackBarService.showError('Apple Sign-In is not available on this device');
        return null;
      }

      // Trigger the sign-in flow
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
        webAuthenticationOptions: WebAuthenticationOptions(
          clientId: 'com.example.eureka-square', // TODO: Replace with your service ID
          redirectUri: Uri.parse('https://eureka-square.firebaseapp.com/__/auth/handler'),
        ),
      );

      AppLogger.info('Apple credential obtained');

      // Create OAuth credential for Firebase
      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      // Sign in to Firebase
      final userCredential = await _firebaseAuth.signInWithCredential(oauthCredential);

      // Update display name if provided by Apple
      if (appleCredential.givenName != null || appleCredential.familyName != null) {
        final displayName = [
          appleCredential.givenName,
          appleCredential.familyName,
        ].where((name) => name != null).join(' ');

        if (displayName.isNotEmpty) {
          await userCredential.user?.updateDisplayName(displayName);
          await userCredential.user?.reload();
        }
      }

      AppLogger.info('Apple Sign-In successful: ${userCredential.user?.email ?? "No email"}');
      SnackBarService.showSuccess('Signed in with Apple!');

      return _firebaseAuth.currentUser;
    } on SignInWithAppleAuthorizationException catch (e) {
      AppLogger.error('Apple Sign-In authorization error', error: e);

      if (e.code == AuthorizationErrorCode.canceled) {
        SnackBarService.showInfo('Sign-in cancelled');
      } else if (e.code == AuthorizationErrorCode.failed) {
        SnackBarService.showError('Apple Sign-In failed');
      } else if (e.code == AuthorizationErrorCode.invalidResponse) {
        SnackBarService.showError('Invalid response from Apple');
      } else {
        SnackBarService.showError('Apple Sign-In error: ${e.message}');
      }

      return null;
    } on FirebaseAuthException catch (e) {
      AppLogger.error('Apple sign-in Firebase error', error: e);
      _handleAuthException(e);
      rethrow;
    } catch (e) {
      AppLogger.error('Apple sign-in error', error: e);
      SnackBarService.showError('Apple sign-in failed: ${e.toString()}');
      rethrow;
    }
  }

  /// Link Apple account to existing user
  Future<User?> linkAppleAccount() async {
    try {
      if (currentUser == null) {
        throw Exception('No user is currently signed in');
      }

      AppLogger.info('Linking Apple account to existing user');

      if (!await SignInWithApple.isAvailable()) {
        SnackBarService.showError('Apple Sign-In is not available on this device');
        return null;
      }

      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
        webAuthenticationOptions: WebAuthenticationOptions(
          clientId: 'com.example.eureka-square', // TODO: Replace with your service ID
          redirectUri: Uri.parse('https://eureka-square.firebaseapp.com/__/auth/handler'),
        ),
      );

      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      final userCredential = await currentUser!.linkWithCredential(oauthCredential);

      AppLogger.info('Apple account linked successfully');
      SnackBarService.showSuccess('Apple account linked!');

      return userCredential.user;
    } on SignInWithAppleAuthorizationException catch (e) {
      AppLogger.error('Link Apple account authorization error', error: e);

      if (e.code == AuthorizationErrorCode.canceled) {
        SnackBarService.showInfo('Linking cancelled');
      } else {
        SnackBarService.showError('Failed to link Apple account');
      }

      return null;
    } on FirebaseAuthException catch (e) {
      AppLogger.error('Link Apple account error', error: e);
      _handleAuthException(e);
      rethrow;
    } catch (e) {
      AppLogger.error('Link Apple account error', error: e);
      SnackBarService.showError('Failed to link Apple account');
      rethrow;
    }
  }

  /// Unlink a provider from the current user
  Future<void> unlinkProvider(String providerId) async {
    try {
      if (currentUser == null) {
        throw Exception('No user is currently signed in');
      }

      await currentUser!.unlink(providerId);
      AppLogger.info('Provider unlinked: $providerId');
      SnackBarService.showSuccess('Account unlinked successfully');
    } on FirebaseAuthException catch (e) {
      AppLogger.error('Unlink provider error', error: e);
      _handleAuthException(e);
      rethrow;
    }
  }

  // ═══════════════════════════════════════════════════════════
  // COMMON OPERATIONS
  // ═══════════════════════════════════════════════════════════

  /// Sign out
  Future<void> signOut() async {
    try {
      // Sign out from Firebase
      await _firebaseAuth.signOut();
      AppLogger.info('User signed out');
    } catch (e) {
      AppLogger.error('Sign out error', error: e);
      rethrow;
    }
  }

  /// Delete account
  Future<void> deleteAccount() async {
    try {
      await currentUser?.delete();
      AppLogger.info('Account deleted');
    } on FirebaseAuthException catch (e) {
      AppLogger.error('Delete account error', error: e);
      _handleAuthException(e);
      rethrow;
    }
  }

  /// Update display name
  Future<void> updateDisplayName(String displayName) async {
    try {
      await currentUser?.updateDisplayName(displayName);
      await currentUser?.reload();
      AppLogger.info('Display name updated: $displayName');
    } catch (e) {
      AppLogger.error('Update display name error', error: e);
      rethrow;
    }
  }

  /// Update photo URL
  Future<void> updatePhotoURL(String photoURL) async {
    try {
      await currentUser?.updatePhotoURL(photoURL);
      await currentUser?.reload();
      AppLogger.info('Photo URL updated');
    } catch (e) {
      AppLogger.error('Update photo URL error', error: e);
      rethrow;
    }
  }

  /// Link email/password to existing account
  Future<User?> linkEmailPassword({required String email, required String password}) async {
    try {
      final credential = EmailAuthProvider.credential(email: email, password: password);

      final userCredential = await currentUser?.linkWithCredential(credential);
      AppLogger.info('Email/password linked to account');
      return userCredential?.user;
    } on FirebaseAuthException catch (e) {
      AppLogger.error('Link email/password error', error: e);
      _handleAuthException(e);
      rethrow;
    }
  }

  // ═══════════════════════════════════════════════════════════
  // ERROR HANDLING
  // ═══════════════════════════════════════════════════════════

  void _handleAuthException(FirebaseAuthException e) {
    String message;

    switch (e.code) {
      case 'user-not-found':
        message = 'No user found with this email.';
        break;
      case 'wrong-password':
        message = 'Wrong password provided.';
        break;
      case 'email-already-in-use':
        message = 'An account already exists with this email.';
        break;
      case 'invalid-email':
        message = 'The email address is invalid.';
        break;
      case 'weak-password':
        message = 'The password is too weak.';
        break;
      case 'operation-not-allowed':
        message = 'This sign-in method is not enabled.';
        break;
      case 'user-disabled':
        message = 'This user account has been disabled.';
        break;
      case 'invalid-verification-code':
        message = 'Invalid OTP code. Please try again.';
        break;
      case 'invalid-verification-id':
        message = 'Verification session expired. Please resend OTP.';
        break;
      case 'quota-exceeded':
        message = 'SMS quota exceeded. Please try again later.';
        break;
      case 'invalid-phone-number':
        message = 'The phone number format is invalid.';
        break;
      case 'missing-phone-number':
        message = 'Please provide a phone number.';
        break;
      case 'requires-recent-login':
        message = 'Please sign in again to perform this action.';
        break;
      case 'network-request-failed':
        message = 'Network error. Please check your connection.';
        break;
      default:
        message = 'Authentication failed: ${e.message ?? "Unknown error"}';
    }

    SnackBarService.showError(message);
  }
}

/// Provider for FirebaseAuthService
@Riverpod(keepAlive: true)
FirebaseAuthService firebaseAuthService(Ref ref) {
  return FirebaseAuthService();
}

/// Provider for current user
@riverpod
Stream<User?> authStateChanges(Ref ref) {
  final authService = ref.watch(firebaseAuthServiceProvider);
  return authService.authStateChanges;
}

/// Provider for current user snapshot
@riverpod
User? currentUser(Ref ref) {
  return ref.watch(authStateChangesProvider).value;
}

/// Provider for is signed in status
@riverpod
bool isSignedIn(Ref ref) {
  final user = ref.watch(currentUserProvider);
  return user != null;
}
