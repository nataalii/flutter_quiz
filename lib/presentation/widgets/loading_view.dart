import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// Full-screen Lottie loading indicator.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message = 'Cooking up recipes…'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Lottie.asset(
            'assets/lottie/loading.json',
            width: 140,
            height: 140,
            repeat: true,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}
