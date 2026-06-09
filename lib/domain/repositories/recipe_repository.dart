import '../../data/models/recipe.dart';
import '../../data/models/recipe_page.dart';

/// Abstraction the presentation layer depends on. Keeping the contract in the
/// domain layer lets us swap the data source (e.g. for tests) without touching
/// the UI or state notifiers.
abstract interface class RecipeRepository {
  Future<RecipePage> getRecipes({required int limit, required int skip});

  Future<Recipe> getRecipeById(int id);
}
