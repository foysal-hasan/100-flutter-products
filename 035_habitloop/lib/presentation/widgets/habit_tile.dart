import 'package:habitloop/core/core.dart';

import '../../domain/habit.dart';
import '../../domain/streaks.dart';
import '../pages/habit_page.dart';
import 'habit_visuals.dart';
import 'log_sheet.dart';

/// Card of a habit for one day. The round button does the quick action, a tap
/// opens the habit, a long press the amount and excuse.
class HabitTile extends StatelessWidget {
  const HabitTile({super.key, required this.habit, required this.day});

  final Habit habit;
  final DateTime day;

  void _advance(BuildContext context) {
    final next = habit.advanced(day);
    if (habit.kind == HabitKind.limit) {
      final cubit = context.read<CollectionCubit<Habit>>();
      context.undoToast(
        '${habit.describe(next.amountOn(day))} logged',
        () => cubit.update(habit),
      );
    }
    context.saveDay(habit, next, day);
  }

  @override
  Widget build(BuildContext context) {
    final today = context.today;
    final pauses = context.pauses;
    final status = habit.statusOn(day, today, pauses);
    final skipped = status == DayStatus.skipped;
    final limit = habit.kind == HabitKind.limit;
    final filled = status == DayStatus.done && !limit;
    final color = Color(habit.color);
    final ink = filled ? Colors.white : context.colors.onSurface;
    final soft = filled ? Colors.white70 : context.muted;
    final amount = habit.amountOn(day);
    final over = limit && amount > habit.target;
    return Semantics(
      container: true,
      child: Material(
        color: filled ? color : context.colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: filled ? color : context.colors.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push<void>(HabitPage(habitId: habit.id)),
          onLongPress: () => showLogSheet(context, habit, day),
          child: Opacity(
            opacity: skipped ? 0.55 : 1,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 8, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(
                        habit.icon.data,
                        size: 26,
                        color: filled ? Colors.white : context.readable(color),
                      ),
                      _ActionButton(
                        habit: habit,
                        day: day,
                        filled: filled,
                        skipped: skipped,
                        onPressed: () => _advance(context),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    habit.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium?.copyWith(
                      color: ink,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    switch (habit.kind) {
                      _ when skipped => 'Excused',
                      HabitKind.check => currentStreak(
                        habit,
                        today,
                        pauses,
                      ).phrase,
                      HabitKind.amount =>
                        '$amount of ${habit.describe(habit.target)}',
                      HabitKind.limit =>
                        over
                            ? '${amount - habit.target} over the limit'
                            : '$amount of ${habit.describe(habit.target)} used',
                    },
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: over ? context.colors.error : soft,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.habit,
    required this.day,
    required this.filled,
    required this.skipped,
    required this.onPressed,
  });

  final Habit habit;
  final DateTime day;
  final bool filled;
  final bool skipped;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = context.readable(Color(habit.color));
    final counts = habit.kind != HabitKind.check;
    return IconButton(
      tooltip: filled
          ? 'Undo ${habit.name}'
          : counts
          ? 'Add one to ${habit.name}'
          : 'Complete ${habit.name}',
      onPressed: onPressed,
      icon: filled
          ? const Icon(
              Icons.check_circle_rounded,
              size: 32,
              color: Colors.white,
            )
          : SizedBox.square(
              dimension: 32,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: counts ? habit.progressOn(day) : 0,
                    strokeWidth: 3.5,
                    color: color,
                    backgroundColor: color.withValues(alpha: 0.25),
                  ),
                  if (counts || skipped)
                    Icon(
                      skipped ? Icons.redo_rounded : Icons.add_rounded,
                      size: 18,
                      color: color,
                    ),
                ],
              ),
            ),
    );
  }
}
