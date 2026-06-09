import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/dio_client.dart';
import '../../data/datasources/recipe_remote_data_source.dart';
import '../../data/models/recipe.dart';
import '../../data/repositories/recipe_repository_impl.dart';
import '../../domain/repositories/recipe_repository.dart';

/// Dependency-injection graph, wired top-to-bottom with Riverpod providers.
final dioProvider = Provider<Dio>((ref) {
  final dio = DioClient.create();
  ref.onDispose(dio.close);
  return dio;
});

final recipeRemoteDataSourceProvider = Provider<RecipeRemoteDataSource>((ref) {
  return RecipeRemoteDataSource(ref.watch(dioProvider));
});

final recipeRepositoryProvider = Provider<RecipeRepository>((ref) {
  return RecipeRepositoryImpl(ref.watch(recipeRemoteDataSourceProvider));
});

/// Detail data for a single recipe, keyed by id. [FutureProvider.family] gives
/// us loading/error/data states for free and caches per id.
final recipeDetailProvider =
    FutureProvider.family<Recipe, int>((ref, id) async {
  return ref.watch(recipeRepositoryProvider).getRecipeById(id);
});
