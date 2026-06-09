import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/api_constants.dart';
import '../../core/network/api_exception.dart';
import '../../domain/repositories/recipe_repository.dart';
import 'providers.dart';
import 'recipe_list_state.dart';

/// Owns all business logic for the list screen: first load, pagination and
/// refresh. The UI only reads this state and calls its methods.
class RecipeListNotifier extends StateNotifier<RecipeListState> {
  RecipeListNotifier(this._repository) : super(const RecipeListState()) {
    loadInitial();
  }

  final RecipeRepository _repository;

  Future<void> loadInitial() async {
    state = state.copyWith(status: ListStatus.loading, clearError: true);
    try {
      final page = await _repository.getRecipes(
        limit: ApiConstants.pageSize,
        skip: 0,
      );
      state = state.copyWith(
        status: ListStatus.success,
        recipes: page.recipes,
        hasMore: page.hasMore,
      );
    } on ApiException catch (e) {
      state = state.copyWith(status: ListStatus.error, errorMessage: e.message);
    }
  }

  /// Pull-to-refresh: reload from the top without flashing the full-screen
  /// loader (the RefreshIndicator already shows progress).
  Future<void> refresh() async {
    try {
      final page = await _repository.getRecipes(
        limit: ApiConstants.pageSize,
        skip: 0,
      );
      state = state.copyWith(
        status: ListStatus.success,
        recipes: page.recipes,
        hasMore: page.hasMore,
        clearError: true,
      );
    } on ApiException catch (e) {
      state = state.copyWith(status: ListStatus.error, errorMessage: e.message);
    }
  }

  /// Loads the next page when the user scrolls near the bottom.
  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore) return;
    state = state.copyWith(isLoadingMore: true);
    try {
      final page = await _repository.getRecipes(
        limit: ApiConstants.pageSize,
        skip: state.recipes.length,
      );
      state = state.copyWith(
        recipes: [...state.recipes, ...page.recipes],
        hasMore: page.hasMore,
        isLoadingMore: false,
      );
    } on ApiException {
      // Keep the existing list; just stop the footer spinner on failure.
      state = state.copyWith(isLoadingMore: false);
    }
  }
}

final recipeListProvider =
    StateNotifierProvider<RecipeListNotifier, RecipeListState>((ref) {
  return RecipeListNotifier(ref.watch(recipeRepositoryProvider));
});
