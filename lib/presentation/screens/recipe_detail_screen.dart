import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/recipe.dart';
import '../state/providers.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/recipe_image.dart';

/// Recipe Detail screen: a large Hero image, an overlapping content sheet with
/// tonal metric tiles, the ingredients list and a step-by-step instruction
/// timeline. Sections fade/slide in via [AnimatedEntrance].
class RecipeDetailScreen extends ConsumerWidget {
  const RecipeDetailScreen({super.key, required this.recipeId});

  final int recipeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(recipeDetailProvider(recipeId));

    return Scaffold(
      body: detail.when(
        loading: () => const _Overlayed(child: LoadingView(message: 'Loading recipe…')),
        error: (error, _) => _Overlayed(
          child: ErrorView(
            message: error.toString(),
            onRetry: () => ref.invalidate(recipeDetailProvider(recipeId)),
          ),
        ),
        data: (recipe) => _RecipeDetailContent(recipe: recipe),
      ),
    );
  }
}

/// Puts a glass back button over a centered state widget.
class _Overlayed extends StatelessWidget {
  const _Overlayed({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        const SafeArea(child: _GlassBackButton(dark: true)),
      ],
    );
  }
}

class _GlassBackButton extends StatelessWidget {
  const _GlassBackButton({this.dark = false});
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Material(
        color: dark
            ? AppTheme.ink.withValues(alpha: 0.08)
            : Colors.black.withValues(alpha: 0.35),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => Navigator.of(context).maybePop(),
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: Icon(
              Icons.arrow_back_rounded,
              color: dark ? AppTheme.ink : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _RecipeDetailContent extends StatelessWidget {
  const _RecipeDetailContent({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 320,
          pinned: true,
          stretch: true,
          backgroundColor: AppTheme.brandDeep,
          leading: const _GlassBackButton(),
          flexibleSpace: FlexibleSpaceBar(
            stretchModes: const [StretchMode.zoomBackground],
            background: Stack(
              fit: StackFit.expand,
              children: [
                RecipeImage(
                  imageUrl: recipe.image,
                  heroTag: 'recipe-image-${recipe.id}',
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.0, 0.4, 1.0],
                      colors: [
                        Color(0x88000000),
                        Colors.transparent,
                        Color(0x33000000),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Transform.translate(
            offset: const Offset(0, -28),
            child: Container(
              decoration: const BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(child: _Grabber()),
                  const SizedBox(height: 18),
                  AnimatedEntrance(child: _Header(recipe: recipe)),
                  const SizedBox(height: 20),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 90),
                    child: _MetricTiles(recipe: recipe),
                  ),
                  if (recipe.tags.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 150),
                      child: _Tags(tags: recipe.tags),
                    ),
                  ],
                  const SizedBox(height: 28),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 210),
                    child: _Ingredients(ingredients: recipe.ingredients),
                  ),
                  const SizedBox(height: 28),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 270),
                    child: _Instructions(instructions: recipe.instructions),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Grabber extends StatelessWidget {
  const _Grabber();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 5,
      decoration: BoxDecoration(
        color: const Color(0xFFCBD8D3),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _SoftChip(
              icon: Icons.public,
              label: recipe.cuisine,
              color: AppTheme.brand,
            ),
            const SizedBox(width: 8),
            _SoftChip(
              icon: Icons.bolt,
              label: recipe.difficulty,
              color: AppTheme.accent,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          recipe.name,
          style: const TextStyle(
            fontSize: 27,
            height: 1.12,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            color: AppTheme.ink,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (int i = 1; i <= 5; i++)
              Icon(
                recipe.rating >= i
                    ? Icons.star_rounded
                    : (recipe.rating >= i - 0.5
                        ? Icons.star_half_rounded
                        : Icons.star_outline_rounded),
                size: 20,
                color: AppTheme.rating,
              ),
            const SizedBox(width: 8),
            Text(
              recipe.rating.toStringAsFixed(1),
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: AppTheme.ink,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '(${recipe.reviewCount} reviews)',
              style: const TextStyle(
                color: Color(0xFF7C8A86),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SoftChip extends StatelessWidget {
  const _SoftChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTiles extends StatelessWidget {
  const _MetricTiles({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      _TileData(Icons.timer_outlined, 'Prep', '${recipe.prepTimeMinutes}m', AppTheme.brand),
      _TileData(Icons.local_dining_outlined, 'Cook', '${recipe.cookTimeMinutes}m', AppTheme.brandDeep),
      _TileData(Icons.schedule_rounded, 'Total', '${recipe.totalTimeMinutes}m', AppTheme.indigo),
      _TileData(Icons.local_fire_department_rounded, 'Calories', '${recipe.caloriesPerServing}', AppTheme.coral),
      _TileData(Icons.people_alt_rounded, 'Servings', '${recipe.servings}', AppTheme.accent),
      if (recipe.mealType.isNotEmpty)
        _TileData(Icons.restaurant_rounded, 'Meal', recipe.mealType.first, const Color(0xFF6D8B3A)),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;
        final columns = constraints.maxWidth >= 520 ? 4 : 3;
        final tileWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final t in tiles)
              SizedBox(width: tileWidth, child: _MetricTile(data: t)),
          ],
        );
      },
    );
  }
}

class _TileData {
  const _TileData(this.icon, this.label, this.value, this.color);
  final IconData icon;
  final String label;
  final String value;
  final Color color;
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.data});

  final _TileData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6ECEA)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: data.color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(data.icon, size: 18, color: data.color),
          ),
          const SizedBox(height: 8),
          Text(
            data.value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: AppTheme.ink,
            ),
          ),
          Text(
            data.label,
            style: const TextStyle(
              color: Color(0xFF7C8A86),
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _Tags extends StatelessWidget {
  const _Tags({required this.tags});

  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final tag in tags) Chip(label: Text('#$tag')),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.icon,
    required this.title,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 22,
          decoration: BoxDecoration(
            gradient: AppTheme.brandGradient,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Icon(icon, color: AppTheme.brand, size: 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 19,
            letterSpacing: -0.3,
            color: AppTheme.ink,
          ),
        ),
        if (trailing != null) ...[
          const Spacer(),
          Text(
            trailing!,
            style: const TextStyle(
              color: Color(0xFF7C8A86),
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ],
    );
  }
}

class _Ingredients extends StatelessWidget {
  const _Ingredients({required this.ingredients});

  final List<String> ingredients;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(
          icon: Icons.shopping_basket_rounded,
          title: 'Ingredients',
          trailing: '${ingredients.length} items',
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE6ECEA)),
          ),
          child: Column(
            children: [
              for (final item in ingredients)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: AppTheme.brand.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: AppTheme.brand,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppTheme.ink,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Instructions extends StatelessWidget {
  const _Instructions({required this.instructions});

  final List<String> instructions;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(
          icon: Icons.format_list_numbered_rounded,
          title: 'Instructions',
          trailing: '${instructions.length} steps',
        ),
        const SizedBox(height: 16),
        for (int i = 0; i < instructions.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        gradient: AppTheme.brandGradient,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    if (i != instructions.length - 1)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: AppTheme.brand.withValues(alpha: 0.20),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: 5,
                      bottom: i == instructions.length - 1 ? 0 : 20,
                    ),
                    child: Text(
                      instructions[i],
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.45,
                        color: AppTheme.ink,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
