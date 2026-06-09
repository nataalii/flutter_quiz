import 'package:dio/dio.dart';

import '../../core/constants/api_constants.dart';
import '../../core/network/api_exception.dart';
import '../models/recipe.dart';
import '../models/recipe_page.dart';

/// Talks to the DummyJSON Recipes endpoints over Dio.
/// Throws [ApiException] (never a raw [DioException]) on failure.
class RecipeRemoteDataSource {
  RecipeRemoteDataSource(this._dio);

  final Dio _dio;

  Future<RecipePage> fetchRecipes({
    required int limit,
    required int skip,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiConstants.recipes,
        queryParameters: {'limit': limit, 'skip': skip},
      );
      return RecipePage.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Recipe> fetchRecipeById(int id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '${ApiConstants.recipes}/$id',
      );
      return Recipe.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
