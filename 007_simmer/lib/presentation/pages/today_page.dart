import 'package:simmer/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/cook_entry.dart';
import '../../domain/meal_plan.dart';
import '../../domain/recipe.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/meal_hero.dart';
import '../widgets/recipe_widgets.dart';
import '../widgets/timer_bar.dart';
import 'journal_page.dart';
import 'match_page.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  static String _greeting(DateTime now, String? name) {
    final part = switch (now.hour) {
      < 12 => 'morning',
      < 18 => 'afternoon',
      _ => 'evening',
    };
    final first = name?.split(' ').first;
    return first == null ? 'Good $part' : 'Good $part, $first';
  }

  @override
  Widget build(BuildContext context) {
    final now = Clock.now();
    final name = context.select((AccountCubit c) => c.state.user?.name);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CollectionView<Recipe>(
          builder: (context, recipes) {
            final meals = mealsOn(
              context.watch<CollectionCubit<PlannedMeal>>().items,
              now,
            );
            final slot = MealSlot.at(now);
            final next =
                meals
                    .where((m) => !m.cooked && m.slot.index >= slot.index)
                    .firstOrNull ??
                meals.where((m) => !m.cooked).firstOrNull;
            final others = meals.where((m) => m != next).toList();
            final quick = recipes.where((r) => r.minutes <= 25).toList();
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                Text(
                  Fmt.pattern('EEEE d MMMM', now),
                  style: context.text.labelLarge?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
                Text(_greeting(now, name), style: context.text.headlineMedium),
                const TimerBar(padding: EdgeInsets.only(top: Gap.md)),
                const SizedBox(height: Gap.lg),
                MealHero(
                  meal: next,
                  recipes: recipes,
                  suggestion: recipes[now.day % recipes.length],
                ),
                for (final meal in others)
                  if (recipes.where((r) => r.id == meal.recipeId).firstOrNull
                      case final recipe?)
                    Padding(
                      padding: const EdgeInsets.only(top: Gap.md),
                      child: RecipeRow(
                        recipe,
                        caption: '${meal.slot.label}, serves ${meal.servings}',
                        trailing: meal.cooked
                            ? Icon(
                                Icons.check_circle_rounded,
                                color: context.colors.tertiary,
                              )
                            : null,
                      ),
                    ),
                const SizedBox(height: Gap.md),
                const _WeekGoal(),
                const SizedBox(height: Gap.md),
                const _UseWhatIHave(),
                SectionHeader(
                  'Ready in 25 minutes',
                  actionLabel: 'All recipes',
                  onAction: () => AppShell.goTo(context, 1),
                ),
                SizedBox(
                  height: 196,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: quick.length,
                    separatorBuilder: (_, _) => const SizedBox(width: Gap.md),
                    itemBuilder: (_, i) => RecipeTile(quick[i]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _WeekGoal extends StatelessWidget {
  const _WeekGoal();

  @override
  Widget build(BuildContext context) {
    final preferences = context.watch<PreferencesCubit>().state;
    final stats = CookingStats.from(
      context.watch<CollectionCubit<CookEntry>>().items,
      Clock.now(),
      firstWeekday: preferences.firstWeekday,
    );
    final goal = preferences.weeklyGoal;
    final left = goal - stats.thisWeek;
    return AppCard(
      onTap: () => context.push<void>(const JournalPage()),
      child: Row(
        spacing: Gap.lg,
        children: [
          ProgressRing(
            size: 60,
            thickness: 7,
            color: context.colors.tertiary,
            value: stats.thisWeek / goal,
            child: Text(
              '${stats.thisWeek}/$goal',
              style: context.text.labelLarge,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  left <= 0
                      ? 'Weekly goal reached'
                      : '${countLabel(left, 'more cook')} this week',
                  style: context.text.titleMedium,
                ),
                Text(
                  stats.weekStreak == 0
                      ? 'Cook once to start a streak'
                      : '${countLabel(stats.weekStreak, 'week')} in a row',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class _UseWhatIHave extends StatelessWidget {
  const _UseWhatIHave();

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: () => context.push<void>(const MatchPage()),
    child: Row(
      spacing: Gap.lg,
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: context.colors.primary.withValues(alpha: 0.12),
          child: Icon(Icons.kitchen_rounded, color: context.colors.primary),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Use what I have', style: context.text.titleMedium),
              Text(
                'Tick what is in the fridge, see what it makes',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded),
      ],
    ),
  );
}
