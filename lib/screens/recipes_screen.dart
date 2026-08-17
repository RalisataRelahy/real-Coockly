import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app/theme.dart';
import '../providers/recipe_provider.dart';
import '../widgets/category_chip.dart';
import '../widgets/custom_search_bar.dart';
import '../widgets/empty_state.dart';
import '../widgets/recipe_card.dart';

/// Écran 2 — Recettes (Recipes)
/// Propose une recherche en temps réel, un filtrage par catégorie et une grille de recettes responsive.
class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    final initialQuery = context.read<RecipeProvider>().searchQuery;
    _searchController = TextEditingController(text: initialQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final horizontalMargin = AppSpacing.getHorizontalMargin(context);

    final recipeProvider = context.watch<RecipeProvider>();
    final recipes = recipeProvider.filteredRecipes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Toutes les Recettes'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalMargin,
                vertical: AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Barre de recherche réutilisable
                  CustomSearchBar(
                    controller: _searchController,
                    hintText: 'Rechercher une recette, ingrédient...',
                    onChanged: (value) {
                      recipeProvider.setSearchQuery(value);
                    },
                    onClear: () {
                      recipeProvider.clearSearch();
                    },
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // Barre de puces de catégories
                  SizedBox(
                    height: 48,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: RecipeProvider.categories.length,
                      itemBuilder: (context, index) {
                        final cat = RecipeProvider.categories[index];
                        final isSelected =
                            recipeProvider.selectedCategory == cat;
                        return CategoryChip(
                          label: cat,
                          selected: isSelected,
                          onSelected: (_) {
                            recipeProvider.selectCategory(cat);
                          },
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xxl),

                  // En-tête de résultats
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${recipes.length} ${recipes.length > 1 ? 'recettes trouvées' : 'recette trouvée'}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (recipeProvider.searchQuery.isNotEmpty ||
                          recipeProvider.selectedCategory != 'Toutes')
                        TextButton.icon(
                          onPressed: () {
                            _searchController.clear();
                            recipeProvider.clearSearch();
                            recipeProvider.selectCategory('Toutes');
                          },
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('Réinitialiser'),
                        ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Liste ou Grille ou Etat Vide
                  Expanded(
                    child: recipes.isEmpty
                        ? EmptyState(
                            onReset: () {
                              _searchController.clear();
                              recipeProvider.clearSearch();
                              recipeProvider.selectCategory('Toutes');
                            },
                          )
                        : LayoutBuilder(
                            builder: (context, constraints) {
                              final crossAxisCount = constraints.maxWidth >= 900
                                  ? 3
                                  : (constraints.maxWidth >= 600 ? 2 : 1);

                              return GridView.builder(
                                physics: const BouncingScrollPhysics(),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: crossAxisCount,
                                      childAspectRatio: 0.82,
                                      crossAxisSpacing: AppSpacing.xl,
                                      mainAxisSpacing: AppSpacing.xl,
                                    ),
                                itemCount: recipes.length,
                                itemBuilder: (context, index) {
                                  return RecipeCard(recipe: recipes[index]);
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
