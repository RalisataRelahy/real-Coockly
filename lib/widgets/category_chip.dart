import 'package:flutter/material.dart';
import '../app/theme.dart';

/// Widget réutilisable représentant une puce de catégorie pour le filtrage.
class CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final IconData? icon;

  const CategoryChip({
    super.key,
    required this.label,
    required this.selected,
    this.onSelected,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final selectedBg = isDark
        ? AppTheme.primaryGreenDark
        : AppTheme.primaryGreen;
    final unselectedBg = isDark
        ? AppTheme.surfaceDark
        : Colors.white;

    final selectedTextColor = isDark
        ? AppTheme.backgroundDark
        : Colors.white;
    final unselectedTextColor = isDark
        ? AppTheme.textLight
        : AppTheme.textDark;

    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.md),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onSelected != null ? () => onSelected!(!selected) : null,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: selected ? selectedBg : unselectedBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected
                    ? selectedBg
                    : (isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : Colors.black.withValues(alpha: 0.08)),
                width: 1.5,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: selectedBg.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 18,
                    color: selected ? selectedTextColor : unselectedTextColor,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? selectedTextColor : unselectedTextColor,
                    fontWeight: selected ? FontWeight.bold : FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
