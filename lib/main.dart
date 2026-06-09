import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

void main() {
  // ProviderScope is the root store for all Riverpod providers.
  runApp(const ProviderScope(child: RecipeBookApp()));
}
