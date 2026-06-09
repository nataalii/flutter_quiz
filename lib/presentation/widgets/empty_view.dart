import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// Shown when a successful request returns no recipes.
class EmptyView extends StatelessWidget {
  const EmptyView({super.key, this.message = 'No recipes found.'});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Lottie.asset('assets/lottie/empty.json', width: 130, height: 130),
          const SizedBox(height: 8),
          Text(
            message,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
