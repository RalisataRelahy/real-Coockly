import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recipe_provider.dart';
import '../providers/theme_provider.dart';
import 'router.dart';
import 'theme.dart';

/// Widget racine de l'application Cookly.
class CooklyApp extends StatelessWidget {
  const CooklyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => RecipeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp.router(
            title: 'Cookly - Recettes de cuisine',
            debugShowCheckedModeBanner: false,

            // Configuration des Thèmes Material 3
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,

            // Navigation avec GoRouter
            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }
}
