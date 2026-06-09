/// Centralized API configuration for the DummyJSON Recipes service.
class ApiConstants {
  const ApiConstants._();

  static const String baseUrl = 'https://dummyjson.com';
  static const String recipes = '/recipes';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  /// Page size used for paginated list requests.
  static const int pageSize = 20;
}
