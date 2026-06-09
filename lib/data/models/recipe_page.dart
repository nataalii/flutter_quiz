import 'recipe.dart';

/// One page of recipes plus the pagination metadata returned by DummyJSON.
class RecipePage {
  const RecipePage({
    required this.recipes,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<Recipe> recipes;
  final int total;
  final int skip;
  final int limit;

  /// Whether more recipes exist beyond what has been loaded so far.
  bool get hasMore => skip + recipes.length < total;

  factory RecipePage.fromJson(Map<String, dynamic> json) {
    final raw = json['recipes'] as List<dynamic>? ?? const [];
    return RecipePage(
      recipes: raw
          .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: json['total'] as int? ?? raw.length,
      skip: json['skip'] as int? ?? 0,
      limit: json['limit'] as int? ?? raw.length,
    );
  }
}
