import 'package:moodlight/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/mood_stats.dart';
import '../widgets/fields.dart';
import '../widgets/layout.dart';
import '../widgets/mood_context.dart';
import '../widgets/today_cards.dart';

class GoalsPage extends StatelessWidget {
  const GoalsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Weekly goals')),
    bottomNavigationBar: BottomAction(
      label: 'New goal',
      icon: Icons.add_rounded,
      onPressed: () => context.sheet<void>((_) => const GoalSheet()),
    ),
    body: CollectionView<Goal>(
      empty: const EmptyState(
        icon: Icons.flag_outlined,
        title: 'No goals yet',
        message: 'Choose an activity and how many days a week feel right.',
      ),
      builder: (context, goals) {
        final entries = context.entries;
        final now = DateTime.now();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          children: [
            Text(
              'A day counts when you tick the activity in a check-in.',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            for (final goal in goals) ...[
              GoalRow(
                goal: goal,
                onTap: () => context.sheet<void>((_) => GoalSheet(goal: goal)),
              ),
              _GoalHistory(
                weeks: [
                  for (var i = 7; i >= 0; i--)
                    goalDays(
                      goal,
                      entries,
                      DateTime(now.year, now.month, now.day - 7 * i),
                    ),
                ],
                goal: goal,
                streak: goalStreak(goal, entries, now),
              ),
            ],
          ],
        );
      },
    ),
  );
}

/// Eight weeks as squares, filled when the goal was met.
class _GoalHistory extends StatelessWidget {
  const _GoalHistory({
    required this.weeks,
    required this.goal,
    required this.streak,
  });

  final List<int> weeks;
  final Goal goal;
  final int streak;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(6, 10, 6, 20),
    child: Row(
      children: [
        for (final days in weeks)
          Container(
            width: 20,
            height: 20,
            margin: const EdgeInsets.only(right: 6),
            decoration: BoxDecoration(
              color: context.colors.tertiary.withValues(
                alpha: days >= goal.perWeek
                    ? 1
                    : 0.1 + 0.4 * days / goal.perWeek,
              ),
              borderRadius: BorderRadius.circular(7),
            ),
          ),
        const Spacer(),
        Text(
          streak == 0
              ? 'Eight weeks'
              : '$streak ${streak == 1 ? 'week' : 'weeks'} in a row',
          style: context.text.labelMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

/// Adds or edits a goal. [activityId] preselects the activity of a new one.
class GoalSheet extends StatefulWidget {
  const GoalSheet({super.key, this.goal, this.activityId});

  final Goal? goal;
  final String? activityId;

  @override
  State<GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends State<GoalSheet> {
  late String? _activityId = widget.goal?.activityId ?? widget.activityId;
  late int _perWeek = widget.goal?.perWeek ?? 3;

  Future<void> _save(String activityId) async {
    final goal = Goal(
      id: widget.goal?.id ?? newId(),
      activityId: activityId,
      perWeek: _perWeek,
      createdAt: widget.goal?.createdAt ?? DateTime.now(),
    );
    final cubit = context.read<CollectionCubit<Goal>>();
    context.pop<void>();
    await (widget.goal == null ? cubit.add(goal) : cubit.update(goal));
  }

  @override
  Widget build(BuildContext context) {
    final goal = widget.goal;
    final used = {
      for (final g in context.goals)
        if (g.id != goal?.id) g.activityId,
    };
    final options = context.activities
        .where((a) => !a.isArchived && !used.contains(a.id))
        .toList();
    final selected = _activityId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          goal == null ? 'New goal' : 'Edit goal',
          style: context.text.headlineSmall,
        ),
        const FieldLabel('Activity', top: 16),
        WrapChoice<String?>(
          values: [for (final a in options) a.id],
          selected: selected,
          labelOf: (id) => options.firstWhere((a) => a.id == id).name,
          onSelected: (id) => setState(() => _activityId = id),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: Text('Days a week', style: context.text.titleMedium),
            ),
            QuantityStepper(
              value: _perWeek,
              max: 7,
              onChanged: (n) => setState(() => _perWeek = n),
            ),
          ],
        ),
        const SizedBox(height: 22),
        FilledButton(
          onPressed: selected == null ? null : () => _save(selected),
          child: Text(selected == null ? 'Choose an activity' : 'Save goal'),
        ),
        if (goal != null)
          TextButton(
            onPressed: () => context
              ..removeWithUndo<Goal>(goal, 'Goal deleted')
              ..pop<void>(),
            child: const Text('Delete goal'),
          ),
      ],
    );
  }
}
