import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/recipe.dart';
import 'glass_pill.dart';
import 'recipe_image.dart';

/// Premium list card: full-bleed image with a gradient scrim, the title and
/// cuisine overlaid in white, frosted-glass badges, and a clean metrics strip.
/// An implicit [AnimatedScale] gives tactile press feedback.
class RecipeCard extends StatefulWidget {
  const RecipeCard({super.key, required this.recipe, required this.onTap});

  final Recipe recipe;
  final VoidCallback onTap;

  @override
  State<RecipeCard> createState() => _RecipeCardState();
}

class _RecipeCardState extends State<RecipeCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (mounted) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;

    return AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 130),
      curve: Curves.easeOut,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: AppTheme.brandDeep.withValues(alpha: 0.16),
              blurRadius: 22,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Card(
          margin: EdgeInsets.zero,
          child: InkWell(
            onTap: widget.onTap,
            onTapDown: (_) => _setPressed(true),
            onTapUp: (_) => _setPressed(false),
            onTapCancel: () => _setPressed(false),
            child: Column(
              children: [
                Expanded(child: _ImageHeader(recipe: recipe)),
                _MetricsStrip(recipe: recipe),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ImageHeader extends StatelessWidget {
  const _ImageHeader({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        RecipeImage(
          imageUrl: recipe.image,
          heroTag: 'recipe-image-${recipe.id}',
        ),
        // Scrim so overlaid white text stays legible.
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.45, 1.0],
              colors: [Colors.transparent, Color(0xE6000000)],
            ),
          ),
        ),
        Positioned(
          top: 12,
          left: 12,
          child: GlassPill(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.public, size: 13, color: Colors.white),
                const SizedBox(width: 4),
                Text(recipe.cuisine, style: _pillTextStyle),
              ],
            ),
          ),
        ),
        Positioned(
          top: 12,
          right: 12,
          child: GlassPill(
            tint: AppTheme.rating,
            opacity: 0.85,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star_rounded, size: 14, color: Colors.white),
                const SizedBox(width: 3),
                Text(recipe.rating.toStringAsFixed(1), style: _pillTextStyle),
              ],
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 14,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DifficultyTag(difficulty: recipe.difficulty),
              const SizedBox(height: 8),
              Text(
                recipe.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DifficultyTag extends StatelessWidget {
  const _DifficultyTag({required this.difficulty});

  final String difficulty;

  @override
  Widget build(BuildContext context) {
    final color = switch (difficulty.toLowerCase()) {
      'easy' => const Color(0xFF34D399),
      'medium' => AppTheme.accent,
      _ => AppTheme.coral,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.bolt, size: 13, color: Colors.white),
          const SizedBox(width: 3),
          Text(difficulty, style: _pillTextStyle),
        ],
      ),
    );
  }
}

class _MetricsStrip extends StatelessWidget {
  const _MetricsStrip({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
      child: Row(
        children: [
          _Metric(
            icon: Icons.schedule_rounded,
            value: '${recipe.totalTimeMinutes}',
            unit: 'min',
            color: AppTheme.brand,
          ),
          _divider(),
          _Metric(
            icon: Icons.local_fire_department_rounded,
            value: '${recipe.caloriesPerServing}',
            unit: 'kcal',
            color: AppTheme.coral,
          ),
          _divider(),
          _Metric(
            icon: Icons.people_alt_rounded,
            value: '${recipe.servings}',
            unit: 'serves',
            color: AppTheme.indigo,
          ),
        ],
      ),
    );
  }

  Widget _divider() => Container(
        width: 1,
        height: 30,
        color: const Color(0xFFE6ECEA),
      );
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.icon,
    required this.value,
    required this.unit,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 19, color: color),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.ink,
            ),
          ),
          Text(
            unit,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF7C8A86),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

const _pillTextStyle = TextStyle(
  color: Colors.white,
  fontSize: 11.5,
  fontWeight: FontWeight.w700,
);
