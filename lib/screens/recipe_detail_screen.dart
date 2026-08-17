import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../app/theme.dart';
import '../providers/recipe_provider.dart';

/// Écran 3 — Détail d'une Recette (Recipe Detail)
/// Navigue vers `/recipe/:id`, extrait le paramètre d'ID et affiche toutes les détails de la recette.
class RecipeDetailScreen extends StatefulWidget {
  final int recipeId;

  const RecipeDetailScreen({super.key, required this.recipeId});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  // Liste locale pour cocher les ingrédients lors de la préparation
  final Set<int> _checkedIngredients = {};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final horizontalMargin = AppSpacing.getHorizontalMargin(context);

    final recipeProvider = context.watch<RecipeProvider>();
    final recipe = recipeProvider.getRecipeById(widget.recipeId);

    if (recipe == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Recette introuvable')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.redAccent,
              ),
              const SizedBox(height: AppSpacing.lg),
              const Text('Désolé, cette recette n\'existe pas.'),
              const SizedBox(height: AppSpacing.xl),
              ElevatedButton(
                onPressed: () => context.go('/recipes'),
                child: const Text('Retour aux recettes'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // En-tête Image avec Stack pour les boutons
                Stack(
                  children: [
                    // Image principale
                    Container(
                      height: 340,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(32),
                          bottomRight: Radius.circular(32),
                        ),
                        child: Image.network(
                          recipe.image,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: isDark
                                  ? const Color(0xFF2A3A2F)
                                  : AppTheme.primaryGreenLight,
                              child: const Center(
                                child: Icon(
                                  Icons.restaurant_rounded,
                                  size: 64,
                                  color: AppTheme.primaryGreen,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    // Overlay dégradé pour la lisibilité
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(32),
                            bottomRight: Radius.circular(32),
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.5),
                              Colors.transparent,
                              Colors.black.withOpacity(0.4),
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),
                    ),

                    // Bouton Retour
                    Positioned(
                      top: MediaQuery.of(context).padding.top + AppSpacing.md,
                      left: horizontalMargin,
                      child: CircleAvatar(
                        backgroundColor: isDark
                            ? AppTheme.surfaceDark.withOpacity(0.9)
                            : Colors.white.withOpacity(0.9),
                        child: IconButton(
                          icon: Icon(
                            Icons.arrow_back_rounded,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/recipes');
                            }
                          },
                        ),
                      ),
                    ),

                    // Bouton Favori
                    Positioned(
                      top: MediaQuery.of(context).padding.top + AppSpacing.md,
                      right: horizontalMargin,
                      child: CircleAvatar(
                        backgroundColor: isDark
                            ? AppTheme.surfaceDark.withOpacity(0.9)
                            : Colors.white.withOpacity(0.9),
                        child: IconButton(
                          icon: Icon(
                            recipe.isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: recipe.isFavorite
                                ? Colors.redAccent
                                : (isDark ? Colors.white : Colors.black),
                          ),
                          onPressed: () {
                            recipeProvider.toggleFavorite(recipe.id);
                          },
                        ),
                      ),
                    ),

                    // Badge de catégorie sur l'image
                    Positioned(
                      bottom: AppSpacing.xl,
                      left: horizontalMargin,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.xs + 2,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.primaryGreenDark
                              : AppTheme.primaryGreen,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          recipe.category,
                          style: TextStyle(
                            color: isDark
                                ? AppTheme.backgroundDark
                                : Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.xxl),

                // Contenu principal avec marges généreuses
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalMargin),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Titre de la recette
                      Text(
                        recipe.title,
                        style: theme.textTheme.headlineLarge?.copyWith(
                          fontSize: 28,
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xl),

                      // Cartes de méta-données (Durée, Portions, Difficulté)
                      Row(
                        children: [
                          _buildMetaChip(
                            context,
                            icon: Icons.timer_outlined,
                            label: '${recipe.duration} min',
                            subLabel: 'Temps',
                          ),
                          const SizedBox(width: AppSpacing.md),
                          _buildMetaChip(
                            context,
                            icon: Icons.people_outline_rounded,
                            label: '${recipe.servings} pers.',
                            subLabel: 'Portions',
                          ),
                          const SizedBox(width: AppSpacing.md),
                          _buildMetaChip(
                            context,
                            icon: Icons.bar_chart_rounded,
                            label: recipe.difficulty,
                            subLabel: 'Niveau',
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.xxxl),

                      // Description
                      Text('Description', style: theme.textTheme.titleLarge),
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.surfaceDark : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withOpacity(0.06)
                                : Colors.black.withOpacity(0.05),
                          ),
                        ),
                        child: Text(
                          recipe.description,
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xxxl),

                      // Ingrédients (avec possibilité de cocher)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Ingrédients (${recipe.ingredients.length})',
                            style: theme.textTheme.titleLarge,
                          ),
                          Text(
                            'Cochez au fur et à mesure',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            children: List.generate(recipe.ingredients.length, (
                              index,
                            ) {
                              final ingredient = recipe.ingredients[index];
                              final isChecked = _checkedIngredients.contains(
                                index,
                              );
                              return CheckboxListTile(
                                value: isChecked,
                                activeColor: isDark
                                    ? AppTheme.primaryGreenDark
                                    : AppTheme.primaryGreen,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                title: Text(
                                  ingredient,
                                  style: TextStyle(
                                    decoration: isChecked
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: isChecked
                                        ? (isDark
                                              ? AppTheme.textMutedDark
                                              : AppTheme.textMutedLight)
                                        : null,
                                    fontWeight: isChecked
                                        ? FontWeight.normal
                                        : FontWeight.w600,
                                  ),
                                ),
                                onChanged: (bool? value) {
                                  setState(() {
                                    if (value == true) {
                                      _checkedIngredients.add(index);
                                    } else {
                                      _checkedIngredients.remove(index);
                                    }
                                  });
                                },
                              );
                            }),
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xxxl),

                      // Étapes de préparation
                      Text(
                        'Étapes de préparation (${recipe.steps.length})',
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      Column(
                        children: List.generate(
                          recipe.steps.length,
                          (index) => _buildStepItem(
                            context,
                            stepNumber: index + 1,
                            instruction: recipe.steps[index],
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xxxl * 1.5),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetaChip(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String subLabel,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.lg,
          horizontal: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.06)
                : Colors.black.withOpacity(0.05),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.2 : 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isDark ? AppTheme.primaryGreenDark : AppTheme.primaryGreen,
              size: 24,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            Text(
              subLabel,
              style: TextStyle(
                fontSize: 11,
                color: isDark
                    ? AppTheme.textMutedDark
                    : AppTheme.textMutedLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepItem(
    BuildContext context, {
    required int stepNumber,
    required String instruction,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.xl),
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.06)
              : Colors.black.withOpacity(0.05),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isDark ? AppTheme.primaryGreenDark : AppTheme.primaryGreen,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$stepNumber',
                style: TextStyle(
                  color: isDark ? AppTheme.backgroundDark : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Text(
              instruction,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
