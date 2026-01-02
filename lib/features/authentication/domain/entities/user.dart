import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';
part 'user.g.dart';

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
  const factory LoginParams({
    required String email,
    required String password,
  }) = _LoginParams;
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
  const factory ResetPasswordParams({
    required String email,
  }) = _ResetPasswordParams;
}
