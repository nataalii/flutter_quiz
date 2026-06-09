/// Domain model for a recipe. Lives in the data layer because it owns the
/// [fromJson] mapping, but is plain/immutable so the UI can use it directly.
class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.image,
    required this.cuisine,
    required this.difficulty,
    required this.cookTimeMinutes,
    required this.prepTimeMinutes,
    required this.rating,
    required this.reviewCount,
    required this.caloriesPerServing,
    required this.servings,
    required this.ingredients,
    required this.instructions,
    required this.tags,
    required this.mealType,
  });

  final int id;
  final String name;
  final String image;
  final String cuisine;
  final String difficulty;
  final int cookTimeMinutes;
  final int prepTimeMinutes;
  final double rating;
  final int reviewCount;
  final int caloriesPerServing;
  final int servings;
  final List<String> ingredients;
  final List<String> instructions;
  final List<String> tags;
  final List<String> mealType;

  /// Total time the recipe takes from start to finish.
  int get totalTimeMinutes => prepTimeMinutes + cookTimeMinutes;

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: _asInt(json['id']),
      name: json['name'] as String? ?? 'Untitled recipe',
      image: json['image'] as String? ?? '',
      cuisine: json['cuisine'] as String? ?? 'Unknown',
      difficulty: json['difficulty'] as String? ?? 'Unknown',
      cookTimeMinutes: _asInt(json['cookTimeMinutes']),
      prepTimeMinutes: _asInt(json['prepTimeMinutes']),
      rating: _asDouble(json['rating']),
      reviewCount: _asInt(json['reviewCount']),
      caloriesPerServing: _asInt(json['caloriesPerServing']),
      servings: _asInt(json['servings']),
      ingredients: _asStringList(json['ingredients']),
      instructions: _asStringList(json['instructions']),
      tags: _asStringList(json['tags']),
      mealType: _asStringList(json['mealType']),
    );
  }

  static int _asInt(Object? value) =>
      value is int ? value : int.tryParse('$value') ?? 0;

  static double _asDouble(Object? value) =>
      value is num ? value.toDouble() : double.tryParse('$value') ?? 0.0;

  static List<String> _asStringList(Object? value) =>
      value is List ? value.map((e) => '$e').toList() : const [];
}
