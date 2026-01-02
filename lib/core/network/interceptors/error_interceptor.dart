import 'package:dio/dio.dart';

import '../../error/failures.dart';
import '../../utils/logger.dart';

/// Error handling interceptor that converts DioException to app Failures
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final failure = _mapExceptionToFailure(err);

    AppLogger.error(
      'API Error: ${failure.userMessage}',
      tag: 'API',
      error: err,
      stackTrace: err.stackTrace,
    );

    // Create a new DioException with the failure attached
    handler.next(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: failure,
        stackTrace: err.stackTrace,
      ),
    );
  }

  /// Map DioException to app Failure
  Failure _mapExceptionToFailure(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutFailure(
          message: 'Connection timeout. Please check your internet connection.',
        );

      case DioExceptionType.connectionError:
        return const NetworkFailure(
          message: 'Unable to connect to the server. Please check your internet connection.',
        );

      case DioExceptionType.badResponse:
        return _handleBadResponse(exception);

      case DioExceptionType.cancel:
        return const UnknownFailure(message: 'Request was cancelled');

      case DioExceptionType.badCertificate:
        return const ServerFailure(message: 'SSL certificate verification failed', code: '495');

      case DioExceptionType.unknown:
        if (exception.message?.contains('SocketException') ?? false) {
          return const NetworkFailure();
        }
        return UnknownFailure(message: exception.message ?? 'An unexpected error occurred');
    }
  }

  /// Handle bad HTTP responses
  Failure _handleBadResponse(DioException exception) {
    final statusCode = exception.response?.statusCode ?? 0;
    final responseData = exception.response?.data;

    // Try to extract error message from response
    String message = 'Request failed';
    if (responseData is Map<String, dynamic>) {
      message =
          responseData['message'] ?? responseData['error'] ?? responseData['detail'] ?? message;

      // Handle validation errors
      if (statusCode == 422 || statusCode == 400) {
        final errors = responseData['errors'];
        if (errors is Map<String, dynamic>) {
          final fieldErrors = errors.map(
            (key, value) =>
                MapEntry(key, value is List ? value.first.toString() : value.toString()),
          );
          return ValidationFailure(message: message, fieldErrors: fieldErrors);
        }
      }
    }

    switch (statusCode) {
      case 400:
        return ValidationFailure(message: message);
      case 401:
        return AuthenticationFailure(message: message);
      case 403:
        return AuthorizationFailure(message: 'Access forbidden: $message');
      case 404:
        return NotFoundFailure(message: 'Resource not found', code: '404');
      case 422:
        return ValidationFailure(message: message);
      case 429:
        return const ServerFailure(
          message: 'Too many requests. Please try again later.',
          code: '429',
        );
      case >= 500:
        return ServerFailure(
          message: 'Server error. Please try again later.',
          code: statusCode.toString(),
        );
      default:
        return ServerFailure(message: message, code: statusCode.toString());
    }
  }
}
