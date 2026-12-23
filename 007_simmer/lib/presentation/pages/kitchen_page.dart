import 'package:simmer/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/cook_entry.dart';
import '../../domain/cookbook.dart';
import '../../domain/recipe.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/kitchen_settings.dart';
import '../widgets/recipe_widgets.dart';
import 'cookbooks_page.dart';
import 'journal_page.dart';
import 'match_page.dart';
import 'recipe_form_page.dart';
import 'staples_page.dart';

/// The user's own corner: writing, collections, journal and settings.
class KitchenPage extends StatelessWidget {
  const KitchenPage({super.key});

  @override
  Widget build(BuildContext context) {
    final name = context.select((AccountCubit c) => c.state.user?.name);
    final preferences = context.watch<PreferencesCubit>().state;
    final recipes = context.watch<CollectionCubit<Recipe>>().items;
    final mine = recipes.where((r) => r.isMine).toList();
    final books = context.watch<CollectionCubit<Cookbook>>().items.length;
    final stats = CookingStats.from(
      context.watch<CollectionCubit<CookEntry>>().items,
      Clock.now(),
      firstWeekday: preferences.firstWeekday,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(
          name == null ? 'My kitchen' : "${name.split(' ').first}'s kitchen",
        ),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const KitchenSettings()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 240,
              mainAxisExtent: 118,
              crossAxisSpacing: Gap.md,
              mainAxisSpacing: Gap.md,
            ),
            children: [
              _Door(
                icon: Icons.auto_stories_rounded,
                title: 'Journal',
                detail: '${stats.weekStreak} week streak',
                onTap: () => context.push<void>(const JournalPage()),
              ),
              _Door(
                icon: Icons.collections_bookmark_rounded,
                title: 'Cookbooks',
                detail: countLabel(books, 'collection'),
                onTap: () => context.push<void>(const CookbooksPage()),
              ),
              _Door(
                icon: Icons.kitchen_rounded,
                title: 'Use what I have',
                detail: preferences.onHand.isEmpty
                    ? 'Nothing ticked'
                    : countLabel(preferences.onHand.length, 'ingredient'),
                onTap: () => context.push<void>(const MatchPage()),
              ),
              _Door(
                icon: Icons.inventory_2_rounded,
                title: 'Staples',
                detail: '${preferences.staples.length} always in',
                onTap: () => context.push<void>(const StaplesPage()),
              ),
            ],
          ),
          SectionHeader(
            'Written by you',
            actionLabel: 'New recipe',
            onAction: () => context.push<void>(const RecipeFormPage()),
          ),
          if (mine.isEmpty)
            EmptyState(
              icon: Icons.edit_note_rounded,
              title: 'Write down a family recipe',
              actionLabel: 'New recipe',
              onAction: () => context.push<void>(const RecipeFormPage()),
            ),
          for (final r in mine) RecipeRow(r),
        ],
      ),
    );
  }
}

class _Door extends StatelessWidget {
  const _Door({
    required this.icon,
    required this.title,
    required this.detail,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: context.colors.primary),
        const Spacer(),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleMedium,
        ),
        Text(
          detail,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
