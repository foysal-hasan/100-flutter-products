import 'package:simmer/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/cook_entry.dart';
import '../../domain/recipe.dart';
import '../actions.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/recipe_widgets.dart';
import 'recipe_page.dart';

class JournalPage extends StatelessWidget {
  const JournalPage({super.key});

  @override
  Widget build(BuildContext context) {
    final preferences = context.watch<PreferencesCubit>().state;
    final recipes = context.watch<CollectionCubit<Recipe>>();
    return Scaffold(
      appBar: AppBar(title: const Text('Cooking journal')),
      body: CollectionView<CookEntry>(
        empty: const EmptyState(
          icon: Icons.auto_stories_outlined,
          title: 'Your first page is blank',
          message: 'Finish a recipe in cook mode and it lands here.',
        ),
        builder: (context, all) {
          final entries = [...all]
            ..sort((a, b) => b.cookedAt.compareTo(a.cookedAt));
          final stats = CookingStats.from(
            entries,
            Clock.now(),
            firstWeekday: preferences.firstWeekday,
          );
          final top = stats.timesCooked.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              Row(
                spacing: Gap.md,
                children: [
                  for (final (label, value) in [
                    ('Cooks', '${entries.length}'),
                    ('Week streak', '${stats.weekStreak}'),
                    ('Avg rating', stats.averageRating.toStringAsFixed(1)),
                  ])
                    Expanded(
                      child: StatTile(label: label, value: value),
                    ),
                ],
              ),
              const SizedBox(height: Gap.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Cooks per week', style: context.text.titleSmall),
                    const SizedBox(height: Gap.md),
                    BarChart(
                      height: 130,
                      color: context.colors.tertiary,
                      highlight: stats.weeks.length - 1,
                      format: (v) => '${v.round()}',
                      points: [
                        for (final (start, count) in stats.weeks)
                          ChartPoint(
                            Fmt.pattern('d/M', start),
                            count.toDouble(),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SectionHeader('On repeat'),
              SizedBox(
                height: 186,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final e in top.take(6))
                      if (recipes.byId(e.key) case final recipe?)
                        Padding(
                          padding: const EdgeInsets.only(right: Gap.md),
                          child: RecipeTile(recipe, width: 136),
                        ),
                  ],
                ),
              ),
              for (final (i, e) in entries.indexed) ...[
                if (i == 0 || entries[i - 1].cookedAt.month != e.cookedAt.month)
                  SectionHeader(Fmt.pattern('MMMM y', e.cookedAt)),
                _EntryCard(entry: e, recipe: recipes.byId(e.recipeId)),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry, required this.recipe});

  final CookEntry entry;
  final Recipe? recipe;

  @override
  Widget build(BuildContext context) {
    final recipe = this.recipe;
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.md),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
        onTap: recipe == null
            ? null
            : () => context.push<void>(RecipePage(id: recipe.id)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Gap.md,
          children: [
            if (recipe != null)
              SizedBox.square(
                dimension: 54,
                child: RecipeArt(recipe, radius: 14),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Text(entry.title, style: context.text.titleSmall),
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(dayLabel(entry.cookedAt), style: muted),
                      if (entry.rating > 0)
                        RatingStars(entry.rating.toDouble(), size: 14),
                    ],
                  ),
                  if (entry.note.isNotEmpty)
                    Text(entry.note, style: context.text.bodyMedium),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Delete entry',
              visualDensity: VisualDensity.compact,
              color: context.colors.onSurfaceVariant,
              onPressed: () =>
                  context.removeWithUndo<CookEntry>(entry, 'Entry'),
              icon: const Icon(Icons.delete_outline_rounded, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
