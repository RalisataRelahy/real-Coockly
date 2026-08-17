import 'package:flutter/material.dart';
import '../data/recipe_data.dart';
import '../models/recipe.dart';

/// Provider gérant l'état dynamique des recettes, de la recherche et des filtres.
class RecipeProvider extends ChangeNotifier {
  final List<Recipe> _recipes = List.from(RecipeData.initialRecipes);
  String _searchQuery = '';
  String _selectedCategory = 'Toutes';

  List<Recipe> get allRecipes => List.unmodifiable(_recipes);
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  /// Liste des catégories disponibles.
  static const List<String> categories = [
    'Toutes',
    'Petit déjeuner',
    'Entrée',
    'Plat',
    'Dessert',
    'Boisson',
  ];

  /// Recettes filtrées selon la recherche et la catégorie sélectionnée.
  List<Recipe> get filteredRecipes {
    return _recipes.where((recipe) {
      final matchesSearch = recipe.title
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          recipe.description
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          recipe.ingredients.any((ingredient) =>
              ingredient.toLowerCase().contains(_searchQuery.toLowerCase()));

      final matchesCategory = _selectedCategory == 'Toutes' ||
          recipe.category.toLowerCase() == _selectedCategory.toLowerCase();

      return matchesSearch && matchesCategory;
    }).toList();
  }

  /// Recettes populaires (marquées favorites ou premières recettes).
  List<Recipe> get popularRecipes {
    return _recipes.where((r) => r.isFavorite).toList();
  }

  /// Récupère une recette par son identifiant.
  Recipe? getRecipeById(int id) {
    try {
      return _recipes.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Met à jour le terme de recherche.
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Réinitialise la recherche.
  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  /// Sélectionne une catégorie pour le filtrage.
  void selectCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  /// Bascule l'état favori d'une recette.
  void toggleFavorite(int recipeId) {
    final index = _recipes.indexWhere((r) => r.id == recipeId);
    if (index != -1) {
      final recipe = _recipes[index];
      _recipes[index] = recipe.copyWith(isFavorite: !recipe.isFavorite);
      notifyListeners();
    }
  }

  /// Ajoute une nouvelle recette à la liste en mémoire.
  void addRecipe(Recipe recipe) {
    final newId = _recipes.isEmpty
        ? 1
        : _recipes.map((r) => r.id).reduce((a, b) => a > b ? a : b) + 1;
    final recipeToAdd = recipe.copyWith(id: newId);
    _recipes.insert(0, recipeToAdd);
    notifyListeners();
  }
}
