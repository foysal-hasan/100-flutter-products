import 'dart:math' as math;

import 'package:classmate/core/core.dart';

import '../../domain/course.dart';
import '../pages/course_page.dart';

/// Seven-day time grid. Hours span the earliest to the latest lesson.
class WeekGrid extends StatelessWidget {
  const WeekGrid({
    super.key,
    required this.days,
    required this.lessons,
    required this.now,
    required this.onDayTap,
  });

  final List<DateTime> days;
  final List<List<Lesson>> lessons;
  final DateTime now;
  final ValueChanged<DateTime> onDayTap;

  static const _hourHeight = 62.0;
  static const _gutter = 38.0;

  @override
  Widget build(BuildContext context) {
    final all = lessons.expand((l) => l).toList();
    final first = all.isEmpty
        ? 8
        : all.map((l) => l.meeting.startMinute).reduce(math.min) ~/ 60;
    final last = all.isEmpty
        ? 17
        : (all.map((l) => l.meeting.endMinute).reduce(math.max) / 60).ceil();
    final muted = context.text.labelSmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final column = (constraints.maxWidth - _gutter) / 7;
        double top(int minute) => (minute - first * 60) / 60 * _hourHeight;
        final nowMinute = now.hour * 60 + now.minute;
        final today = days.indexWhere((d) => d.isSameDay(now));
        return Column(
          children: [
            Row(
              children: [
                const SizedBox(width: _gutter),
                for (final d in days)
                  Expanded(
                    child: _DayHeader(
                      day: d,
                      isToday: d.isSameDay(now),
                      onTap: () => onDayTap(d),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: (last - first) * _hourHeight + 12,
              child: Stack(
                children: [
                  for (var h = first; h <= last; h++)
                    Positioned(
                      top: (h - first) * _hourHeight,
                      left: 0,
                      right: 0,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: _gutter,
                            child: Text(clockLabel(h * 60), style: muted),
                          ),
                          const Expanded(child: Divider(height: 1)),
                        ],
                      ),
                    ),
                  for (final (i, list) in lessons.indexed)
                    for (final l in list)
                      Positioned(
                        left: _gutter + i * column + 2,
                        width: column - 4,
                        top: top(l.meeting.startMinute) + 1,
                        height: l.meeting.duration / 60 * _hourHeight - 3,
                        child: _Block(l),
                      ),
                  if (today >= 0 &&
                      nowMinute >= first * 60 &&
                      nowMinute <= last * 60)
                    Positioned(
                      left: _gutter + today * column,
                      width: column,
                      top: top(nowMinute) - 1,
                      child: Container(height: 2, color: context.colors.error),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({
    required this.day,
    required this.isToday,
    required this.onTap,
  });

  final DateTime day;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Column(
      children: [
        Text(
          Fmt.pattern('E', day),
          style: context.text.labelSmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isToday ? context.colors.primary : null,
          ),
          child: Text(
            '${day.day}',
            style: context.text.titleSmall?.copyWith(
              color: isToday ? context.colors.onPrimary : null,
            ),
          ),
        ),
      ],
    ),
  );
}

class _Block extends StatelessWidget {
  const _Block(this.lesson);

  final Lesson lesson;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label:
        '${lesson.course.name}, ${clockLabel(lesson.meeting.startMinute)}, ${lesson.room}',
    excludeSemantics: true,
    child: Material(
      color: Color(lesson.course.color),
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push<void>(CoursePage(courseId: lesson.course.id)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(5, 6, 3, 2),
          child: Text(
            '${lesson.course.code.split(' ').first}\n${lesson.room.split(' ').last}',
            overflow: TextOverflow.fade,
            style: context.text.labelSmall?.copyWith(
              color: Colors.white,
              fontSize: 10,
              letterSpacing: 0,
              height: 1.35,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    ),
  );
}
