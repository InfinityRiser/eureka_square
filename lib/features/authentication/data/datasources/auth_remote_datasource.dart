import '../../domain/entities/user.dart';

/// Auth response model containing user and tokens
class AuthResponse {
  final User user;
  final String accessToken;
  final String? refreshToken;

  AuthResponse({required this.user, required this.accessToken, this.refreshToken});
}

/// Remote data source interface for authentication
abstract class AuthRemoteDataSource {
  /// Login with email and password
  Future<AuthResponse> login({required String email, required String password});

  /// Register a new user
  Future<AuthResponse> register({
    required String email,
    required String password,
    String? displayName,
  });

  /// Logout
  Future<void> logout();

  /// Get current user from server
  Future<User> getCurrentUser();

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email);

  /// Verify email with token
  Future<void> verifyEmail(String token);

  /// Refresh access token
  Future<String> refreshToken(String refreshToken);

  /// Update user profile
  Future<User> updateProfile({String? displayName, String? photoUrl});

  /// Change password
  Future<void> changePassword({required String currentPassword, required String newPassword});

  /// Delete user account
  Future<void> deleteAccount();

  // Social Authentication
  Future<AuthResponse?> signInWithGoogle();
  Future<AuthResponse?> signInWithApple();
  Future<AuthResponse?> linkGoogleAccount();
  Future<AuthResponse?> linkAppleAccount();
  Future<void> unlinkProvider(AuthProvider provider);
}

/// Mock implementation for development/testing
class MockAuthRemoteDataSource implements AuthRemoteDataSource {
  @override
  Future<AuthResponse> login({required String email, required String password}) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    // Mock validation
    if (email == 'test@example.com' && password == 'password123') {
      return AuthResponse(
        user: User(
          id: 'user_123',
          email: email,
          displayName: 'Test User',
          isEmailVerified: true,
          createdAt: DateTime.now(),
          lastLoginAt: DateTime.now(),
        ),
        accessToken: 'mock_access_token_${DateTime.now().millisecondsSinceEpoch}',
        refreshToken: 'mock_refresh_token_${DateTime.now().millisecondsSinceEpoch}',
      );
    }

    throw Exception('Invalid credentials');
  }

  @override
  Future<AuthResponse> register({
    required String email,
    required String password,
    String? displayName,
  }) async {
    await Future.delayed(const Duration(seconds: 1));

    return AuthResponse(
      user: User(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        email: email,
        displayName: displayName,
        isEmailVerified: false,
        createdAt: DateTime.now(),
      ),
      accessToken: 'mock_access_token_${DateTime.now().millisecondsSinceEpoch}',
      refreshToken: 'mock_refresh_token_${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<User> getCurrentUser() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return User(
      id: 'user_123',
      email: 'test@example.com',
      displayName: 'Test User',
      isEmailVerified: true,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      lastLoginAt: DateTime.now(),
    );
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await Future.delayed(const Duration(seconds: 1));
  }

  @override
  Future<void> verifyEmail(String token) async {
    await Future.delayed(const Duration(seconds: 1));
  }

  @override
  Future<String> refreshToken(String refreshToken) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return 'new_mock_access_token_${DateTime.now().millisecondsSinceEpoch}';
  }

  @override
  Future<User> updateProfile({String? displayName, String? photoUrl}) async {
    await Future.delayed(const Duration(seconds: 1));
    return User(
      id: 'user_123',
      email: 'test@example.com',
      displayName: displayName ?? 'Test User',
      photoUrl: photoUrl,
      isEmailVerified: true,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    );
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
  }

  @override
  Future<void> deleteAccount() async {
    await Future.delayed(const Duration(seconds: 1));
  }

  @override
  Future<AuthResponse?> signInWithGoogle() async {
    await Future.delayed(const Duration(seconds: 1));
    return null; // Mock can return null
  }

  @override
  Future<AuthResponse?> signInWithApple() async {
    await Future.delayed(const Duration(seconds: 1));
    return null;
  }

  @override
  Future<AuthResponse?> linkGoogleAccount() async {
    await Future.delayed(const Duration(seconds: 1));
    return null;
  }

  @override
  Future<AuthResponse?> linkAppleAccount() async {
    await Future.delayed(const Duration(seconds: 1));
    return null;
  }

  @override
  Future<void> unlinkProvider(AuthProvider provider) async {
    await Future.delayed(const Duration(seconds: 1));
  }
}
