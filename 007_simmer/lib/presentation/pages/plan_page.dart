import 'package:simmer/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/meal_plan.dart';
import '../../domain/recipe.dart';
import '../actions.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/day_plan.dart';

class PlanPage extends StatefulWidget {
  const PlanPage({super.key});

  @override
  State<PlanPage> createState() => _PlanPageState();
}

class _PlanPageState extends State<PlanPage> {
  int _weekOffset = 0;

  Future<void> _repeat(List<PlannedMeal> meals, DateTime weekStart) async {
    final copies = repeatLastWeek(meals, weekStart, newId);
    context.toast(
      copies.isEmpty
          ? 'Nothing to copy from the week before'
          : '${countLabel(copies.length, 'meal')} copied',
    );
    final cubit = context.read<CollectionCubit<PlannedMeal>>();
    for (final meal in copies) {
      await cubit.add(meal);
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = Clock.now();
    final firstWeekday = context.select(
      (PreferencesCubit c) => c.state.firstWeekday,
    );
    final week = weekOf(
      DateTime(now.year, now.month, now.day + _weekOffset * 7),
      firstWeekday: firstWeekday,
    );
    final recipes = context.watch<CollectionCubit<Recipe>>().items;
    return Scaffold(
      appBar: AppBar(
        title: Text(switch (_weekOffset) {
          0 => 'This week',
          1 => 'Next week',
          -1 => 'Last week',
          _ => '${Fmt.dayMonth(week.first)} to ${Fmt.dayMonth(week.last)}',
        }),
        actions: [
          IconButton(
            tooltip: 'Previous week',
            onPressed: () => setState(() => _weekOffset--),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          IconButton(
            tooltip: 'Next week',
            onPressed: () => setState(() => _weekOffset++),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
      body: CollectionView<PlannedMeal>(
        builder: (context, meals) {
          final inWeek = [for (final day in week) ...mealsOn(meals, day)];
          final open = [
            for (final m in inWeek)
              if (!m.cooked)
                if (recipes.where((r) => r.id == m.recipeId).firstOrNull
                    case final recipe?)
                  (recipe, m.servings),
          ];
          final cooked = inWeek.where((m) => m.cooked).length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              AppCard(
                color: context.colors.tertiary,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Gap.md,
                  children: [
                    Text(
                      inWeek.isEmpty
                          ? 'An empty week. Where do we start?'
                          : '${countLabel(inWeek.length, 'meal')} planned, '
                                '$cooked cooked',
                      style: context.text.titleMedium?.copyWith(
                        color: context.colors.onTertiary,
                      ),
                    ),
                    Row(
                      spacing: Gap.sm,
                      children: [
                        Expanded(
                          child: _WeekAction(
                            icon: Icons.add_shopping_cart_rounded,
                            label: 'Shop for it',
                            onPressed: open.isEmpty
                                ? null
                                : () => context.shopFor(open),
                          ),
                        ),
                        Expanded(
                          child: _WeekAction(
                            icon: Icons.content_copy_rounded,
                            label: 'Repeat last',
                            onPressed: () => _repeat(meals, week.first),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              for (final day in week)
                DayPlan(day: day, meals: mealsOn(meals, day)),
            ],
          );
        },
      ),
    );
  }
}

class _WeekAction extends StatelessWidget {
  const _WeekAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    style: FilledButton.styleFrom(
      backgroundColor: context.colors.onTertiary,
      foregroundColor: context.colors.tertiary,
      disabledBackgroundColor: context.colors.onTertiary.withValues(alpha: 0.3),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      minimumSize: const Size(0, 44),
    ),
    onPressed: onPressed,
    icon: Icon(icon, size: 18),
    label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
  );
}
