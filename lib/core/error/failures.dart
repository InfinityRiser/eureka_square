import 'package:flutter/foundation.dart';

/// Base class for all application failures
/// Following clean architecture, failures represent domain-level errors
abstract class Failure {
  final String message;
  final String? code;
  final dynamic originalError;
  final StackTrace? stackTrace;

  const Failure({required this.message, this.code, this.originalError, this.stackTrace});

  @override
  String toString() => 'Failure: $message${code != null ? ' (Code: $code)' : ''}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure &&
          runtimeType == other.runtimeType &&
          message == other.message &&
          code == other.code;

  @override
  int get hashCode => message.hashCode ^ code.hashCode;
}

/// Server-related failures (5xx errors, network timeouts)
class ServerFailure extends Failure {
  const ServerFailure({
    super.message = 'Server error occurred',
    super.code,
    super.originalError,
    super.stackTrace,
  });
}

/// Network-related failures (no connection, DNS failures)
class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'No internet connection',
    super.code,
    super.originalError,
    super.stackTrace,
  });
}

/// Client-side failures (4xx errors)
class ClientFailure extends Failure {
  const ClientFailure({
    super.message = 'Client error occurred',
    super.code,
    super.originalError,
    super.stackTrace,
  });
}

/// Validation failures (invalid input)
class ValidationFailure extends Failure {
  final Map<String, String>? fieldErrors;

  const ValidationFailure({
    super.message = 'Validation failed',
    super.code,
    this.fieldErrors,
    super.originalError,
    super.stackTrace,
  });
}

/// Authentication failures
class AuthenticationFailure extends Failure {
  const AuthenticationFailure({
    super.message = 'Authentication failed',
    super.code,
    super.originalError,
    super.stackTrace,
  });
}

/// Authorization failures (insufficient permissions)
class AuthorizationFailure extends Failure {
  const AuthorizationFailure({
    super.message = 'Insufficient permissions',
    super.code,
    super.originalError,
    super.stackTrace,
  });
}

/// Data not found failures
class NotFoundFailure extends Failure {
  const NotFoundFailure({
    super.message = 'Resource not found',
    super.code,
    super.originalError,
    super.stackTrace,
  });
}

/// Cache-related failures
class CacheFailure extends Failure {
  const CacheFailure({
    super.message = 'Cache error occurred',
    super.code,
    super.originalError,
    super.stackTrace,
  });
}

/// Timeout failures
class TimeoutFailure extends Failure {
  const TimeoutFailure({
    super.message = 'Request timed out',
    super.code,
    super.originalError,
    super.stackTrace,
  });
}

/// Unknown/unexpected failures
class UnknownFailure extends Failure {
  const UnknownFailure({
    super.message = 'An unexpected error occurred',
    super.code,
    super.originalError,
    super.stackTrace,
  });
}

/// Email already in use failure (Firebase specific)
class EmailAlreadyInUseFailure extends Failure {
  const EmailAlreadyInUseFailure({
    super.message = 'Email already in use',
    super.code = 'email-already-in-use',
    super.originalError,
    super.stackTrace,
  });
}

/// Weak password failure
class WeakPasswordFailure extends Failure {
  const WeakPasswordFailure({
    super.message = 'Password is too weak',
    super.code = 'weak-password',
    super.originalError,
    super.stackTrace,
  });
}

/// Invalid credentials failure
class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure({
    super.message = 'Invalid email or password',
    super.code = 'invalid-credentials',
    super.originalError,
    super.stackTrace,
  });
}

/// User not found failure
class UserNotFoundFailure extends Failure {
  const UserNotFoundFailure({
    super.message = 'User not found',
    super.code = 'user-not-found',
    super.originalError,
    super.stackTrace,
  });
}

/// Operation cancelled by user (e.g., dismissing a sign-in dialog)
class CancelledFailure extends Failure {
  const CancelledFailure({
    super.message = 'Operation cancelled',
    super.code = 'user-cancelled',
    super.originalError,
    super.stackTrace,
  });
}

/// Extension to convert failures to user-friendly messages
extension FailureExtension on Failure {
  String get userMessage {
    if (this is NetworkFailure) {
      return 'Please check your internet connection and try again';
    } else if (this is ServerFailure) {
      return 'Server is temporarily unavailable. Please try again later';
    } else if (this is TimeoutFailure) {
      return 'Request timed out. Please try again';
    } else if (this is EmailAlreadyInUseFailure) {
      return 'This email is already registered. Try logging in instead';
    } else if (this is WeakPasswordFailure) {
      return 'Password must be at least 8 characters with uppercase, lowercase, and numbers';
    } else if (this is InvalidCredentialsFailure) {
      return 'Invalid email or password. Please try again';
    } else if (this is ValidationFailure) {
      return message;
    } else if (this is AuthenticationFailure) {
      return 'Authentication failed. Please log in again';
    } else if (this is AuthorizationFailure) {
      return 'You don\'t have permission to perform this action';
    } else if (this is NotFoundFailure) {
      return 'The requested resource was not found';
    }
    return 'Something went wrong. Please try again';
  }

  /// Whether to show technical details (only in debug mode)
  String get developerMessage {
    if (kDebugMode) {
      return '''
Failure Type: ${runtimeType.toString()}
Message: $message
Code: ${code ?? 'N/A'}
Original Error: ${originalError?.toString() ?? 'N/A'}
Stack Trace: ${stackTrace?.toString() ?? 'N/A'}
''';
    }
    return userMessage;
  }
}
