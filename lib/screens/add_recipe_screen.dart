import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../app/theme.dart';
import '../models/recipe.dart';
import '../providers/recipe_provider.dart';

/// Écran 4 — Ajouter une Recette (Add Recipe)
/// Formulaire complet avec validation pour ajouter dynamiquement une nouvelle recette en mémoire.
/// Version responsive : s'adapte aux mobiles, tablettes (portrait/paysage) et à l'échelle de police système.
class AddRecipeScreen extends StatefulWidget {
  const AddRecipeScreen({super.key});

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _durationController = TextEditingController();
  final _ingredientsController = TextEditingController();
  final _stepsController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _servingsController = TextEditingController(text: '4');

  String _selectedCategory = 'Plat';
  String _selectedDifficulty = 'Facile';

  final List<String> _categories = [
    'Petit déjeuner',
    'Entrée',
    'Plat',
    'Dessert',
    'Boisson',
  ];

  final List<String> _difficulties = ['Facile', 'Moyen', 'Difficile'];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    _imageUrlController.dispose();
    _servingsController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final ingredients = _ingredientsController.text
          .split(RegExp(r'[\n,]'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      final steps = _stepsController.text
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      final defaultImage =
          'https://images.unsplash.com/photo-1495521821757-a1efb6729352?auto=format&fit=crop&w=800&q=80';

      final newRecipe = Recipe(
        id: 0, // Sera calculé dans le provider
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        image: _imageUrlController.text.trim().isNotEmpty
            ? _imageUrlController.text.trim()
            : defaultImage,
        category: _selectedCategory,
        duration: int.parse(_durationController.text.trim()),
        servings: int.tryParse(_servingsController.text.trim()) ?? 4,
        difficulty: _selectedDifficulty,
        ingredients: ingredients,
        steps: steps,
        isFavorite: false,
      );

      context.read<RecipeProvider>().addRecipe(newRecipe);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'La recette "${newRecipe.title}" a été ajoutée avec succès ! 🎉',
          ),
          backgroundColor: AppTheme.primaryGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );

      context.go('/recipes');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final horizontalMargin = AppSpacing.getHorizontalMargin(context);
    final screenWidth = MediaQuery.of(context).size.width;

    // Largeur max du formulaire : un peu plus large sur les grandes tablettes/paysage
    final maxFormWidth = screenWidth > 1200 ? 900.0 : 800.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajouter une Recette'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxFormWidth),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: horizontalMargin,
                vertical: AppSpacing.xl,
              ),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Créer une nouvelle création culinaire 🍳',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Remplissez les informations ci-dessous pour ajouter votre recette au catalogue.',
                      style: theme.textTheme.bodyMedium,
                    ),

                    const SizedBox(height: AppSpacing.xxl),

                    // Champ : Titre de la recette
                    _buildFieldSection(
                      title: 'Titre de la recette *',
                      child: TextFormField(
                        controller: _titleController,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'Ex: Tarte fine aux pommes et cannelle',
                          prefixIcon: Icon(Icons.restaurant_rounded),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Veuillez saisir un titre de recette.';
                          }
                          if (value.trim().length < 3) {
                            return 'Le titre doit contenir au moins 3 caractères.';
                          }
                          return null;
                        },
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // Grille responsive : Catégorie, Difficulté, Durée, Portions.
                    // Le nombre de colonnes s'adapte à la largeur réelle disponible
                    // (1 sur petit mobile, 2 sur mobile large, 4 sur tablette/paysage).
                    _ResponsiveFieldGrid(
                      spacing: AppSpacing.lg,
                      runSpacing: AppSpacing.xl,
                      minItemWidth: 200,
                      children: [
                        _buildFieldSection(
                          title: 'Catégorie *',
                          child: DropdownButtonFormField<String>(
                            value: _selectedCategory,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.category_rounded),
                            ),
                            items: _categories.map((cat) {
                              return DropdownMenuItem(
                                value: cat,
                                child: Text(
                                  cat,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedCategory = val);
                              }
                            },
                          ),
                        ),
                        _buildFieldSection(
                          title: 'Difficulté *',
                          child: DropdownButtonFormField<String>(
                            value: _selectedDifficulty,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.bar_chart_rounded),
                            ),
                            items: _difficulties.map((diff) {
                              return DropdownMenuItem(
                                value: diff,
                                child: Text(
                                  diff,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedDifficulty = val);
                              }
                            },
                          ),
                        ),
                        _buildFieldSection(
                          title: 'Temps (minutes) *',
                          child: TextFormField(
                            controller: _durationController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              hintText: 'Ex: 25',
                              prefixIcon: Icon(Icons.timer_rounded),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Durée requise.';
                              }
                              final duration = int.tryParse(value.trim());
                              if (duration == null || duration <= 0) {
                                return 'Saisissez une durée valide > 0.';
                              }
                              return null;
                            },
                          ),
                        ),
                        _buildFieldSection(
                          title: 'Portions (personnes)',
                          child: TextFormField(
                            controller: _servingsController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              hintText: 'Ex: 4',
                              prefixIcon: Icon(Icons.people_rounded),
                            ),
                            validator: (value) {
                              if (value != null && value.trim().isNotEmpty) {
                                final servings = int.tryParse(value.trim());
                                if (servings == null || servings <= 0) {
                                  return 'Portions valides > 0.';
                                }
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // Champ : Description (icône déplacée à côté du label,
                    // évite le hack de padding fixe qui casse avec une échelle de police élevée)
                    _buildFieldSection(
                      title: 'Description *',
                      icon: Icons.description_rounded,
                      child: TextFormField(
                        controller: _descriptionController,
                        maxLines: 3,
                        minLines: 3,
                        decoration: const InputDecoration(
                          hintText:
                          'Décrivez votre recette en quelques phrases alléchantes...',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Veuillez saisir une description.';
                          }
                          return null;
                        },
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // Champ : URL Image (Optionnelle)
                    _buildFieldSection(
                      title: 'URL de l\'image (optionnel)',
                      child: TextFormField(
                        controller: _imageUrlController,
                        keyboardType: TextInputType.url,
                        decoration: const InputDecoration(
                          hintText: 'https://images.unsplash.com/...',
                          prefixIcon: Icon(Icons.image_rounded),
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // Champ : Ingrédients
                    _buildFieldSection(
                      title:
                      'Ingrédients (un par ligne ou séparés par des virgules) *',
                      icon: Icons.shopping_basket_rounded,
                      child: TextFormField(
                        controller: _ingredientsController,
                        maxLines: 4,
                        minLines: 4,
                        decoration: const InputDecoration(
                          hintText:
                          '250g de farine\n2 œufs frais\n100ml de lait demi-écrémé',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Veuillez saisir au moins un ingrédient.';
                          }
                          return null;
                        },
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // Champ : Étapes de préparation
                    _buildFieldSection(
                      title: 'Étapes de préparation (une étape par ligne) *',
                      icon: Icons.list_alt_rounded,
                      child: TextFormField(
                        controller: _stepsController,
                        maxLines: 5,
                        minLines: 5,
                        decoration: const InputDecoration(
                          hintText:
                          'Mélanger la farine et les œufs dans un grand cul de poule.\nIncorporer le lait doucement.\nCuire dans une poêle chaude.',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Veuillez saisir au moins une étape de préparation.';
                          }
                          return null;
                        },
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xxxl),

                    // Bouton de Soumission "Ajouter la recette"
                    // Hauteur minimale (au lieu de fixe) pour rester correct
                    // même avec une échelle de police système élevée.
                    SizedBox(
                      width: double.infinity,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 56),
                        child: ElevatedButton.icon(
                          onPressed: _submitForm,
                          icon: const Icon(
                            Icons.add_circle_outline_rounded,
                            size: 22,
                          ),
                          label: const Text(
                            'Ajouter la recette',
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(
                      height: AppSpacing.xxxl +
                          MediaQuery.of(context).padding.bottom,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldSection({
    required String title,
    required Widget child,
    IconData? icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: Colors.grey.shade600),
              const SizedBox(width: AppSpacing.xs),
            ],
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        child,
      ],
    );
  }
}

/// Grille responsive générique : calcule le nombre de colonnes en fonction
/// de la largeur réellement disponible plutôt que de breakpoints fixes liés
/// au type d'appareil. Fonctionne aussi bien en portrait, paysage,
/// multi-fenêtrage (split-screen) ou sur pliables.
class _ResponsiveFieldGrid extends StatelessWidget {
  const _ResponsiveFieldGrid({
    required this.children,
    required this.minItemWidth,
    this.spacing = 12,
    this.runSpacing = 12,
  });

  final List<Widget> children;
  final double minItemWidth;
  final double spacing;
  final double runSpacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;

        // Nombre de colonnes possible sans passer sous minItemWidth
        int columns = (availableWidth / (minItemWidth + spacing)).floor();
        columns = columns.clamp(1, children.length);

        final itemWidth =
            (availableWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: runSpacing,
          children: children
              .map((child) => SizedBox(width: itemWidth, child: child))
              .toList(),
        );
      },
    );
  }
}