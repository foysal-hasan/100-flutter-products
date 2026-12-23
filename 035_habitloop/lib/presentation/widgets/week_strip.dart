import 'package:habitloop/core/core.dart';

import '../../domain/habit.dart';
import '../../domain/schedule.dart';
import 'habit_visuals.dart';

/// The last seven days as small rings.
class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.habits,
    required this.today,
    required this.daysAgo,
    required this.onSelect,
  });

  final List<Habit> habits;
  final DateTime today;
  final int daysAgo;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final pauses = context.pauses;
    return Row(
      children: [
        for (var i = 6; i >= 0; i--)
          Expanded(
            child: _DayRing(
              day: addDays(today, -i),
              value: completionOn(habits, addDays(today, -i), today, pauses),
              selected: i == daysAgo,
              onTap: () => onSelect(i),
            ),
          ),
      ],
    );
  }
}

class _DayRing extends StatelessWidget {
  const _DayRing({
    required this.day,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  final DateTime day;
  final double value;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: '${Fmt.weekday(day)}, ${Fmt.percent(value)}',
    excludeSemantics: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? context.colors.primary.withValues(alpha: 0.12)
              : null,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Text(
              Fmt.pattern('E', day),
              style: context.text.labelSmall?.copyWith(
                color: selected ? context.colors.primary : context.muted,
              ),
            ),
            const SizedBox(height: 6),
            ProgressRing(
              value: value,
              size: 36,
              thickness: 4,
              child: Text('${day.day}', style: context.text.labelMedium),
            ),
          ],
        ),
      ),
    ),
  );
}
