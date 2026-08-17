import 'package:flutter/material.dart';
import '../app/theme.dart';

/// Widget affichant un état vide élégant lorsqu'aucune recette ne correspond.
class EmptyState extends StatelessWidget {
  final String title;
  final String description;
  final VoidCallback? onReset;

  const EmptyState({
    super.key,
    this.title = 'Aucune recette trouvée',
    this.description =
        'Essayez de modifier votre recherche ou de réinitialiser les filtres pour découvrir de délicieuses idées.',
    this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xxl,
          vertical: AppSpacing.xxxl,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              decoration: BoxDecoration(
                color: isDark
                    ? AppTheme.surfaceDark
                    : AppTheme.primaryGreenLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.no_meals_rounded,
                size: 64,
                color: isDark
                    ? AppTheme.primaryGreenDark
                    : AppTheme.primaryGreen,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              description,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            if (onReset != null) ...[
              const SizedBox(height: AppSpacing.xxl),
              ElevatedButton.icon(
                onPressed: onReset,
                icon: const Icon(Icons.refresh_rounded, size: 20),
                label: const Text('Réinitialiser les filtres'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
