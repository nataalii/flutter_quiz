import 'package:dio/dio.dart';

/// A single, UI-friendly exception type for the whole app.
///
/// Dio's low-level [DioException] is translated into this so that the
/// presentation layer never has to know about networking details.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          'The connection timed out. Check your internet and try again.',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          'Could not reach the server. Check your internet connection.',
        );
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        if (code == 404) {
          return const ApiException('Recipe not found.');
        }
        return ApiException('Server error${code != null ? ' ($code)' : ''}.');
      case DioExceptionType.cancel:
        return const ApiException('Request was cancelled.');
      case DioExceptionType.badCertificate:
        return const ApiException('A security error occurred.');
      case DioExceptionType.unknown:
        return const ApiException('Something went wrong. Please try again.');
    }
  }

  @override
  String toString() => message;
}
