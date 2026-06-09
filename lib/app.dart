import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'presentation/screens/recipe_list_screen.dart';

class RecipeBookApp extends StatelessWidget {
  const RecipeBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recipe Book',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const RecipeListScreen(),
    );
  }
}
