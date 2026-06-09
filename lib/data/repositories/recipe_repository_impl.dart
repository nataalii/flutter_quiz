import '../../domain/repositories/recipe_repository.dart';
import '../datasources/recipe_remote_data_source.dart';
import '../models/recipe.dart';
import '../models/recipe_page.dart';

/// Default [RecipeRepository] backed by the remote DummyJSON data source.
class RecipeRepositoryImpl implements RecipeRepository {
  RecipeRepositoryImpl(this._remote);

  final RecipeRemoteDataSource _remote;

  @override
  Future<RecipePage> getRecipes({required int limit, required int skip}) {
    return _remote.fetchRecipes(limit: limit, skip: skip);
  }

  @override
  Future<Recipe> getRecipeById(int id) {
    return _remote.fetchRecipeById(id);
  }
}
