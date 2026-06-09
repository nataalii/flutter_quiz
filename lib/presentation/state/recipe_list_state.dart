import '../../data/models/recipe.dart';

enum ListStatus { initial, loading, success, error }

/// Immutable UI state for the recipe list, including pagination flags.
class RecipeListState {
  const RecipeListState({
    this.status = ListStatus.initial,
    this.recipes = const [],
    this.errorMessage,
    this.hasMore = true,
    this.isLoadingMore = false,
  });

  final ListStatus status;
  final List<Recipe> recipes;
  final String? errorMessage;
  final bool hasMore;
  final bool isLoadingMore;

  bool get isInitialLoading =>
      status == ListStatus.loading && recipes.isEmpty;

  bool get isEmpty => status == ListStatus.success && recipes.isEmpty;

  RecipeListState copyWith({
    ListStatus? status,
    List<Recipe>? recipes,
    String? errorMessage,
    bool clearError = false,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return RecipeListState(
      status: status ?? this.status,
      recipes: recipes ?? this.recipes,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}
