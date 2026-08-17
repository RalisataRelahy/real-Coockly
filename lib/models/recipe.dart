/// Modèle représentant une recette de cuisine dans Cookly.
class Recipe {
  final int id;
  final String title;
  final String description;
  final String image;
  final String category;
  final int duration; // en minutes
  final List<String> ingredients;
  final List<String> steps;
  final bool isFavorite;
  final int servings;
  final String difficulty;

  Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.category,
    required this.duration,
    required this.ingredients,
    required this.steps,
    this.isFavorite = false,
    this.servings = 4,
    this.difficulty = 'Moyen',
  });

  /// Crée une copie de la recette avec possibilité d'éditer certaines propriétés.
  Recipe copyWith({
    int? id,
    String? title,
    String? description,
    String? image,
    String? category,
    int? duration,
    List<String>? ingredients,
    List<String>? steps,
    bool? isFavorite,
    int? servings,
    String? difficulty,
  }) {
    return Recipe(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      image: image ?? this.image,
      category: category ?? this.category,
      duration: duration ?? this.duration,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      isFavorite: isFavorite ?? this.isFavorite,
      servings: servings ?? this.servings,
      difficulty: difficulty ?? this.difficulty,
    );
  }
}
