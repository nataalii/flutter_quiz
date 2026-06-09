import 'dart:developer' as developer;

import 'package:dio/dio.dart';

import '../constants/api_constants.dart';

/// Builds a configured [Dio] instance: base URL, timeouts and a logging
/// interceptor. Kept in one place so networking config lives in a single file.
class DioClient {
  const DioClient._();

  static Dio create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        responseType: ResponseType.json,
        headers: {'Accept': 'application/json'},
      ),
    );

    dio.interceptors.add(_LoggingInterceptor());
    return dio;
  }
}

/// Lightweight logging interceptor for requests, responses and errors.
class _LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    developer.log('→ ${options.method} ${options.uri}', name: 'dio');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    developer.log(
      '← ${response.statusCode} ${response.requestOptions.uri}',
      name: 'dio',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    developer.log(
      '✗ ${err.requestOptions.uri} → ${err.message}',
      name: 'dio',
      error: err,
    );
    handler.next(err);
  }
}
