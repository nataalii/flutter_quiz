import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../state/recipe_list_notifier.dart';
import '../state/recipe_list_state.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';

/// Recipe List screen: grid of cards with loading / error / empty states,
/// pull-to-refresh and infinite-scroll pagination.
class RecipeListScreen extends ConsumerStatefulWidget {
  const RecipeListScreen({super.key});

  @override
  ConsumerState<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends ConsumerState<RecipeListScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 400) {
      ref.read(recipeListProvider.notifier).loadMore();
    }
  }

  void _openDetail(int id) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipeId: id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(recipeListProvider);
    final notifier = ref.read(recipeListProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 76,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.brandGradient,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Discover',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
              ),
            ),
            const Text('Recipe Book'),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.restaurant_menu_rounded, size: 22),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppTheme.brand,
        onRefresh: notifier.refresh,
        child: _buildBody(state, notifier),
      ),
    );
  }

  Widget _buildBody(RecipeListState state, RecipeListNotifier notifier) {
    if (state.isInitialLoading) {
      return const LoadingView();
    }

    if (state.status == ListStatus.error && state.recipes.isEmpty) {
      return _scrollable(
        ErrorView(
          message: state.errorMessage ?? 'Something went wrong.',
          onRetry: notifier.loadInitial,
        ),
      );
    }

    if (state.isEmpty) {
      return _scrollable(const EmptyView());
    }

    return _buildGrid(state);
  }

  /// Wrap a non-scrolling state so pull-to-refresh still works.
  Widget _scrollable(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: child,
        ),
      ),
    );
  }

  Widget _buildGrid(RecipeListState state) {
    final width = MediaQuery.sizeOf(context).width;
    final crossAxisCount = width >= 900 ? 3 : (width >= 600 ? 2 : 1);

    return GridView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 18,
        crossAxisSpacing: 18,
        mainAxisExtent: 340,
      ),
      itemCount: state.recipes.length + (state.isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= state.recipes.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final recipe = state.recipes[index];
        // Stagger only the first screenful so later pages appear instantly.
        final delay = index < 8
            ? Duration(milliseconds: 60 * index)
            : Duration.zero;

        return AnimatedEntrance(
          delay: delay,
          child: RecipeCard(
            recipe: recipe,
            onTap: () => _openDetail(recipe.id),
          ),
        );
      },
    );
  }
}
