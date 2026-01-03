import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';
part 'user.g.dart';

/// Authentication provider types
enum AuthProvider {
  email,
  phone,
  google,
  apple,
  anonymous;

  String get displayName {
    switch (this) {
      case AuthProvider.email:
        return 'Email';
      case AuthProvider.phone:
        return 'Phone';
      case AuthProvider.google:
        return 'Google';
      case AuthProvider.apple:
        return 'Apple';
      case AuthProvider.anonymous:
        return 'Anonymous';
    }
  }
}

/// User entity representing an authenticated user
@Freezed()
sealed class User with _$User {
  const factory User({
    required String id,
    required String email,
    String? displayName,
    String? photoUrl,
    String? phoneNumber,
    @Default(false) bool isEmailVerified,
    @Default(false) bool isPhoneVerified,
    DateTime? createdAt,
    DateTime? lastLoginAt,

    /// Primary authentication provider
    @Default(AuthProvider.email) AuthProvider primaryProvider,

    /// All linked authentication providers
    @Default([]) List<AuthProvider> linkedProviders,

    /// OAuth provider data (for Google/Apple)
    Map<String, dynamic>? providerData,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}

/// Authentication status
@Freezed()
sealed class AuthStatus with _$AuthStatus {
  const factory AuthStatus.initial() = AuthStatusInitial;
  const factory AuthStatus.authenticated(User user) = AuthStatusAuthenticated;
  const factory AuthStatus.unauthenticated() = AuthStatusUnauthenticated;
  const factory AuthStatus.loading() = AuthStatusLoading;
}

/// Login parameters
@Freezed()
sealed class LoginParams with _$LoginParams {
  const factory LoginParams({required String email, required String password}) = _LoginParams;
}

/// Register parameters
@Freezed()
sealed class RegisterParams with _$RegisterParams {
  const factory RegisterParams({
    required String email,
    required String password,
    String? displayName,
    String? phoneNumber,
  }) = _RegisterParams;
}

/// Password reset parameters
@Freezed()
sealed class ResetPasswordParams with _$ResetPasswordParams {
  const factory ResetPasswordParams({required String email}) = _ResetPasswordParams;
}

/// Social Authentication parameters (Google/Apple)
@Freezed()
sealed class SocialAuthParams with _$SocialAuthParams {
  const factory SocialAuthParams({
    required AuthProvider provider,
    String? idToken,
    String? accessToken,
    String? authorizationCode,
    Map<String, dynamic>? additionalData,
  }) = _SocialAuthParams;
}
