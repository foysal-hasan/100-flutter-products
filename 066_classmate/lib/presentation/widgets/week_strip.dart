import 'package:classmate/core/core.dart';

import '../../domain/course.dart';
import '../../domain/planner.dart';

/// Seven selectable days with a dot per lesson.
class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.days,
    required this.selected,
    required this.planner,
    required this.onSelected,
  });

  final List<DateTime> days;
  final DateTime selected;
  final Planner planner;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      for (final d in days)
        Expanded(
          child: _DayCell(
            date: d,
            isSelected: d.isSameDay(selected),
            isToday: d.isSameDay(planner.now),
            lessons: planner.lessonsOn(d),
            onTap: () => onSelected(d),
          ),
        ),
    ],
  );
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.isSelected,
    required this.isToday,
    required this.lessons,
    required this.onTap,
  });

  final DateTime date;
  final bool isSelected;
  final bool isToday;
  final List<Lesson> lessons;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tone = isSelected
        ? context.colors.onPrimary
        : isToday
        ? context.colors.primary
        : context.colors.onSurface;
    return Material(
      color: isSelected
          ? context.colors.primary
          : context.colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected || isToday
              ? context.colors.primary
              : context.colors.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              Text(
                Fmt.pattern('E', date),
                style: context.text.labelSmall?.copyWith(color: tone),
              ),
              const SizedBox(height: 4),
              Text(
                '${date.day}',
                style: context.text.titleMedium?.copyWith(color: tone),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 5,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 2,
                  children: [
                    for (final l in lessons.take(4))
                      CircleAvatar(
                        radius: 2.5,
                        backgroundColor: isSelected
                            ? Colors.white
                            : Color(l.course.color),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
