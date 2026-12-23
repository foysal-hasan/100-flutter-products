import 'package:habitloop/core/core.dart';

import '../../domain/habit.dart';
import 'habit_visuals.dart';

/// Edits the amount and the excuse of [habit] on [day].
Future<void> showLogSheet(BuildContext context, Habit habit, DateTime day) =>
    context.sheet<void>((_) => LogSheet(habitId: habit.id, day: day));

class LogSheet extends StatelessWidget {
  const LogSheet({super.key, required this.habitId, required this.day});

  final String habitId;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Habit>>();
    final habit = cubit.byId(habitId);
    if (habit == null) return const SizedBox.shrink();
    final amount = habit.amountOn(day);
    final color = Color(habit.color);
    final skipped = habit.skips.contains(day.dateOnly);
    void set(int value) =>
        context.saveDay(habit, habit.logged(day, value), day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            HabitBadge(habit: habit),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(habit.name, style: context.text.titleLarge),
                  Text(
                    Fmt.weekday(day),
                    style: context.text.bodyMedium?.copyWith(
                      color: context.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: Gap.xl),
        if (habit.kind == HabitKind.check)
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
            ),
            onPressed: () => set(amount > 0 ? 0 : 1),
            icon: Icon(amount > 0 ? Icons.undo_rounded : Icons.check_rounded),
            label: Text(amount > 0 ? 'Not done after all' : 'Mark as done'),
          )
        else ...[
          AmountStepper(
            value: amount,
            target: habit.target,
            unit: habit.unit,
            isLimit: habit.kind == HabitKind.limit,
            color: color,
            onChanged: set,
          ),
          if (habit.kind == HabitKind.amount && amount < habit.target) ...[
            const SizedBox(height: Gap.lg),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
              ),
              onPressed: () => set(habit.target),
              child: Text('All ${habit.describe(habit.target)}'),
            ),
          ],
        ],
        const SizedBox(height: Gap.sm),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Excuse this day'),
          subtitle: const Text('Ill, travelling, resting. The streak stays.'),
          value: skipped,
          onChanged: (_) => cubit.update(habit.toggleSkip(day)),
        ),
      ],
    );
  }
}

/// Large counter with quick steps of one and a fifth of the target.
class AmountStepper extends StatelessWidget {
  const AmountStepper({
    super.key,
    required this.value,
    required this.target,
    required this.unit,
    required this.color,
    required this.onChanged,
    this.isLimit = false,
  });

  final int value;
  final int target;
  final String unit;
  final Color color;
  final bool isLimit;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final leap = (target / 5).round();
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.filledTonal(
              tooltip: 'One less',
              iconSize: 28,
              onPressed: value > 0 ? () => onChanged(value - 1) : null,
              icon: const Icon(Icons.remove_rounded),
            ),
            SizedBox(
              width: 150,
              child: Column(
                children: [
                  FittedBox(
                    child: Text(
                      '$value',
                      style: context.text.displayMedium?.copyWith(
                        color: isLimit && value > target
                            ? context.colors.error
                            : context.readable(color),
                      ),
                    ),
                  ),
                  Text(
                    '${isLimit ? 'at most' : 'of'} $target $unit',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.muted,
                    ),
                  ),
                ],
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'One more',
              iconSize: 28,
              onPressed: () => onChanged(value + 1),
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
        if (!isLimit && leap > 1) ...[
          const SizedBox(height: Gap.md),
          Wrap(
            spacing: Gap.sm,
            children: [
              for (final step in [leap, leap * 2])
                ActionChip(
                  label: Text('+$step'),
                  onPressed: () => onChanged(value + step),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
