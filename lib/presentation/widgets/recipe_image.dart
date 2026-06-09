import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Cached network image wrapped in a [Hero] so it animates between the list
/// card and the detail screen. Falls back to a placeholder on error.
class RecipeImage extends StatelessWidget {
  const RecipeImage({
    super.key,
    required this.imageUrl,
    required this.heroTag,
    this.fit = BoxFit.cover,
  });

  final String imageUrl;
  final Object heroTag;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Hero(
      tag: heroTag,
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        fit: fit,
        fadeInDuration: const Duration(milliseconds: 350),
        placeholder: (context, url) => Container(
          color: scheme.surfaceContainerHighest,
          child: const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
        errorWidget: (context, url, error) => Container(
          color: scheme.surfaceContainerHighest,
          child: Icon(
            Icons.restaurant_menu,
            color: scheme.onSurfaceVariant,
            size: 36,
          ),
        ),
      ),
    );
  }
}
