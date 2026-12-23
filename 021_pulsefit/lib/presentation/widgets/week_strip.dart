import 'package:pulsefit/core/core.dart';

import '../../domain/plan.dart';

/// Seven pills showing what is planned and done this week.
class WeekStrip extends StatelessWidget {
  const WeekStrip({super.key, required this.week});

  final List<PlannedDay> week;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [for (final day in week) Expanded(child: _DayPill(day))],
  );
}

class _DayPill extends StatelessWidget {
  const _DayPill(this.day);

  final PlannedDay day;

  @override
  Widget build(BuildContext context) {
    final done = day.status == DayStatus.done;
    final isToday = day.date.isSameDay(DateTime.now());
    final tone = done
        ? context.colors.onPrimary
        : day.status == DayStatus.missed
        ? context.colors.error
        : context.colors.onSurfaceVariant;
    return Semantics(
      label: '${Fmt.pattern('EEEE', day.date)}: ${day.status.label}',
      excludeSemantics: true,
      child: Container(
        height: 62,
        decoration: BoxDecoration(
          color: done ? context.colors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            width: isToday ? 2 : 1,
            color: isToday || done
                ? context.colors.primary
                : context.colors.outlineVariant,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 4,
          children: [
            Text(
              Fmt.pattern('E', day.date)[0],
              style: context.text.labelLarge?.copyWith(
                color: done ? context.colors.onPrimary : null,
              ),
            ),
            Icon(
              switch (day.status) {
                DayStatus.done => Icons.check_rounded,
                DayStatus.missed => Icons.close_rounded,
                DayStatus.skipped => Icons.redo_rounded,
                DayStatus.rest => Icons.remove_rounded,
                DayStatus.today ||
                DayStatus.upcoming => Icons.fitness_center_rounded,
              },
              size: 15,
              color: tone,
            ),
          ],
        ),
      ),
    );
  }
}
