import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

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
  /// TODO: Update for google_sign_in 7.x API
  /// Requires: OAuth client ID configuration in Firebase Console
  Future<User?> signInWithGoogle() async {
    // Temporarily disabled - needs google_sign_in 7.x API update
    AppLogger.info('Google Sign-In temporarily disabled - coming soon!');
    SnackBarService.showInfo('Google Sign-In coming soon! Use Email or Phone for now.');
    return null;

    /* TODO: Implement with correct v7.x API
    try {
      final googleSignIn = GoogleSignIn.standard(scopes: ['email', 'profile']);
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      
      if (googleUser == null) return null;
      
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      
      final userCredential = await _firebaseAuth.signInWithCredential(credential);
      return userCredential.user;
    } catch (e) {
      AppLogger.error('Google sign-in error', error: e);
      rethrow;
    }
    */
  }

  // ═══════════════════════════════════════════════════════════
  // APPLE SIGN-IN
  // ═══════════════════════════════════════════════════════════

  /// Sign in with Apple
  /// TODO: Configure Apple Developer credentials
  /// Requires: Apple Developer account setup
  Future<User?> signInWithApple() async {
    // Temporarily disabled - needs Apple Developer configuration
    AppLogger.info('Apple Sign-In temporarily disabled - coming soon!');
    SnackBarService.showInfo('Apple Sign-In coming soon! Use Email or Phone for now.');
    return null;

    /* TODO: Configure Apple Sign-In properly
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
      );
      
      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );
      
      final userCredential = await _firebaseAuth.signInWithCredential(oauthCredential);
      return userCredential.user;
    } catch (e) {
      AppLogger.error('Apple sign-in error', error: e);
      rethrow;
    }
    */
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
