import 'package:dio/dio.dart';

import '../../utils/logger.dart';

/// Custom logging interceptor for Dio HTTP client
class AppLoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    AppLogger.debug(
      '→ ${options.method} ${options.uri}',
      tag: 'HTTP',
    );

    if (options.data != null) {
      AppLogger.debug('Request Body: ${options.data}', tag: 'HTTP');
    }

    if (options.queryParameters.isNotEmpty) {
      AppLogger.debug('Query Params: ${options.queryParameters}', tag: 'HTTP');
    }

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    AppLogger.debug(
      '← ${response.statusCode} ${response.requestOptions.uri}',
      tag: 'HTTP',
    );

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger.error(
      '✗ ${err.response?.statusCode ?? 'NETWORK'} ${err.requestOptions.uri}',
      tag: 'HTTP',
      error: err,
    );

    if (err.response?.data != null) {
      AppLogger.error('Error Response: ${err.response?.data}', tag: 'HTTP');
    }

    handler.next(err);
  }
}
