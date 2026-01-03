import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/user.dart';

/// Abstract authentication repository interface
/// Defines the contract for authentication operations
abstract class AuthRepository {
  /// Login with email and password
  Future<Either<Failure, User>> login(LoginParams params);

  /// Register a new user
  Future<Either<Failure, User>> register(RegisterParams params);

  /// Logout current user
  Future<Either<Failure, void>> logout();

  /// Get current authenticated user
  Future<Either<Failure, User?>> getCurrentUser();

  /// Check if user is authenticated
  Future<bool> isAuthenticated();

  /// Send password reset email
  Future<Either<Failure, void>> sendPasswordResetEmail(String email);

  /// Verify email with token
  Future<Either<Failure, void>> verifyEmail(String token);

  /// Refresh authentication token
  Future<Either<Failure, String>> refreshToken();

  /// Update user profile
  Future<Either<Failure, User>> updateProfile({String? displayName, String? photoUrl});

  /// Change password
  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Delete user account
  Future<Either<Failure, void>> deleteAccount();

  /// Sign in with Google
  Future<Either<Failure, User>> signInWithGoogle();

  /// Sign in with Apple
  Future<Either<Failure, User>> signInWithApple();

  /// Sign in with social provider (generic)
  Future<Either<Failure, User>> signInWithSocialProvider(SocialAuthParams params);

  /// Link Google account to current user
  Future<Either<Failure, User>> linkGoogleAccount();

  /// Link Apple account to current user
  Future<Either<Failure, User>> linkAppleAccount();

  /// Unlink provider from account
  Future<Either<Failure, void>> unlinkProvider(AuthProvider provider);
}
