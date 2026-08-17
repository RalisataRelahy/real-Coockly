import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../app/theme.dart';
import '../providers/recipe_provider.dart';
import '../widgets/category_chip.dart';
import '../widgets/recipe_card.dart';

/// Écran 1 — Accueil (Home)
/// Affiche le message de bienvenue, la section découverte, les catégories et les recettes populaires.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final horizontalMargin = AppSpacing.getHorizontalMargin(context);
    final screenWidth = MediaQuery.of(context).size.width;

    final recipeProvider = context.watch<RecipeProvider>();
    final popularRecipes = recipeProvider.popularRecipes.isEmpty
        ? recipeProvider.allRecipes.take(4).toList()
        : recipeProvider.popularRecipes;

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: horizontalMargin,
                vertical: AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header de bienvenue
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bonjour, Chef ! 👋',
                            style: theme.textTheme.headlineLarge?.copyWith(
                              fontSize: screenWidth > 600 ? 32 : 26,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Qu\'allons-nous cuisiner aujourd\'hui ?',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.surfaceDark
                              : AppTheme.primaryGreenLight,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.restaurant_menu_rounded,
                          color: isDark
                              ? AppTheme.primaryGreenDark
                              : AppTheme.primaryGreen,
                          size: 28,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.xxl),

                  // Grande Card "Découvrez des recettes" (Hero Banner)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [
                                const Color(0xFF1E3A24),
                                const Color(0xFF2A4D30),
                              ]
                            : [
                                const Color(0xFF2E7D32),
                                const Color(0xFF4CAF50),
                              ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: (isDark ? Colors.black : AppTheme.primaryGreen)
                              .withValues(alpha: 0.25),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            '💡 Inspiration du jour',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const Text(
                          'Découvrez nos 12+ recettes gourmandes',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Des entrées savoureuses aux desserts irrésistibles, laissez-vous guider pas à pas.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        ElevatedButton.icon(
                          onPressed: () => context.go('/recipes'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppTheme.primaryGreen,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xl,
                              vertical: AppSpacing.md,
                            ),
                          ),
                          icon: const Icon(Icons.explore_rounded, size: 20),
                          label: const Text('Explorer le catalogue'),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xxxl),

                  // Section Catégories
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Catégories',
                        style: theme.textTheme.titleLarge,
                      ),
                      TextButton(
                        onPressed: () => context.go('/recipes'),
                        child: const Text('Voir tout'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Liste horizontale de catégories
                  SizedBox(
                    height: 50,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: RecipeProvider.categories.length,
                      itemBuilder: (context, index) {
                        final cat = RecipeProvider.categories[index];
                        final isSelected = recipeProvider.selectedCategory == cat;
                        return CategoryChip(
                          label: cat,
                          selected: isSelected,
                          onSelected: (_) {
                            recipeProvider.selectCategory(cat);
                            context.go('/recipes');
                          },
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xxxl),

                  // Section Recettes Populaires
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recettes Populaires 🔥',
                        style: theme.textTheme.titleLarge,
                      ),
                      TextButton(
                        onPressed: () => context.go('/recipes'),
                        child: const Text('Tout voir'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Grille responsive de cartes de recettes
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount = constraints.maxWidth >= 900
                          ? 3
                          : (constraints.maxWidth >= 600 ? 2 : 1);

                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          childAspectRatio: 0.82,
                          crossAxisSpacing: AppSpacing.xl,
                          mainAxisSpacing: AppSpacing.xl,
                        ),
                        itemCount: popularRecipes.length,
                        itemBuilder: (context, index) {
                          return RecipeCard(recipe: popularRecipes[index]);
                        },
                      );
                    },
                  ),

                  const SizedBox(height: AppSpacing.xxxl),

                  // Bouton final permettant d'accéder à toutes les recettes
                  Center(
                    child: SizedBox(
                      width: screenWidth > 600 ? 300 : double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => context.go('/recipes'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.lg,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          side: BorderSide(
                            color: isDark
                                ? AppTheme.primaryGreenDark
                                : AppTheme.primaryGreen,
                            width: 1.5,
                          ),
                        ),
                        icon: const Icon(Icons.menu_book_rounded),
                        label: const Text(
                          'Voir toutes les recettes',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xxxl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
