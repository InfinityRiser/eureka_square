import 'package:dio/dio.dart';

import '../../utils/logger.dart';

/// Authentication interceptor for adding auth headers
class AuthInterceptor extends Interceptor {
  String? _accessToken;
  String? _refreshToken;

  /// Set authentication tokens
  void setTokens({required String accessToken, String? refreshToken}) {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
  }

  /// Clear authentication tokens
  void clearTokens() {
    _accessToken = null;
    _refreshToken = null;
  }

  /// Check if user is authenticated
  bool get isAuthenticated => _accessToken != null;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_accessToken != null) {
      options.headers['Authorization'] = 'Bearer $_accessToken';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401 && _refreshToken != null) {
      // Attempt to refresh token
      try {
        final newToken = await _refreshAccessToken();
        if (newToken != null) {
          _accessToken = newToken;

          // Retry the original request
          final opts = err.requestOptions;
          opts.headers['Authorization'] = 'Bearer $newToken';

          final response = await Dio().fetch(opts);
          return handler.resolve(response);
        }
      } catch (e) {
        AppLogger.error('Token refresh failed', tag: 'Auth', error: e);
      }

      // Token refresh failed, clear tokens
      clearTokens();
    }

    handler.next(err);
  }

  /// Refresh access token (placeholder implementation)
  Future<String?> _refreshAccessToken() async {
    // TODO: Implement actual token refresh logic
    // This would typically make a request to the auth server
    // with the refresh token to get a new access token
    AppLogger.info('Attempting to refresh access token', tag: 'Auth');
    return null;
  }
}
