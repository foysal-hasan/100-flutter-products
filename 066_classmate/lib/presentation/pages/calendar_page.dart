import 'package:classmate/core/core.dart';

import '../../domain/planner.dart';
import '../../domain/study.dart';
import '../planner_context.dart';
import '../widgets/assignment_tile.dart';
import '../widgets/exam_tile.dart';
import '../widgets/lesson_card.dart';

/// Month overview of deadlines, exams and breaks with a day agenda.
class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _day = DateTime.now().dateOnly;

  void _shift(int months) => setState(() {
    _month = DateTime(_month.year, _month.month + months);
    final now = DateTime.now();
    _day = now.year == _month.year && now.month == _month.month
        ? now.dateOnly
        : _month;
  });

  @override
  Widget build(BuildContext context) {
    final planner = context.watchPlanner();
    final first = weekStart(
      _month,
      firstWeekday: context.settings.firstWeekday,
    );
    final lastDay = DateTime(_month.year, _month.month + 1, 0);
    final weeks = ((lastDay.difference(first).inHours / 24).round() ~/ 7) + 1;
    final tasks = planner.assignments
        .where((a) => a.due.isSameDay(_day))
        .toList();
    final exams = planner.exams.where((e) => e.start.isSameDay(_day)).toList();
    final lessons = planner.lessonsOn(_day);
    final pause = planner.breakOn(_day);
    return Scaffold(
      appBar: AppBar(
        title: Text(Fmt.pattern('MMMM y', _month)),
        actions: [
          IconButton(
            tooltip: 'Previous month',
            onPressed: () => _shift(-1),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          IconButton(
            tooltip: 'Next month',
            onPressed: () => _shift(1),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Text(
                    Fmt.pattern(
                      'E',
                      DateTime(first.year, first.month, first.day + i),
                    ),
                    textAlign: TextAlign.center,
                    style: context.text.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          for (var w = 0; w < weeks; w++)
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: _Cell(
                      day: DateTime(
                        first.year,
                        first.month,
                        first.day + w * 7 + i,
                      ),
                      month: _month.month,
                      selected: _day,
                      planner: planner,
                      onTap: (d) => setState(() => _day = d),
                    ),
                  ),
              ],
            ),
          SectionHeader(Fmt.pattern('EEEE, d MMMM', _day)),
          if (pause != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Pill(
                pause.name,
                icon: Icons.beach_access_rounded,
                color: context.colors.tertiary,
              ),
            ),
          if (tasks.isEmpty && exams.isEmpty && lessons.isEmpty)
            Text(
              'Nothing planned.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          for (final e in exams)
            ExamTile(exam: e, course: planner.course(e.courseId)),
          for (final a in tasks)
            AssignmentTile(assignment: a, course: planner.course(a.courseId)),
          for (final l in lessons)
            LessonCard(
              lesson: l,
              now: planner.now,
              presence: planner.presenceIn(l),
            ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.day,
    required this.month,
    required this.selected,
    required this.planner,
    required this.onTap,
  });

  final DateTime day;
  final int month;
  final DateTime selected;
  final Planner planner;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    if (day.month != month) return const SizedBox(height: 50);
    final isSelected = day.isSameDay(selected);
    final isToday = day.isSameDay(planner.now);
    final marks = [
      for (final e in planner.exams)
        if (e.start.isSameDay(day)) context.colors.error,
      for (final a in planner.assignments)
        if (a.due.isSameDay(day))
          Color(planner.course(a.courseId)?.color ?? 0xFF64748B),
    ];
    return InkWell(
      onTap: () => onTap(day),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 46,
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: isSelected
              ? context.colors.primary
              : planner.breakOn(day) != null
              ? context.colors.tertiary.withValues(alpha: 0.16)
              : null,
          borderRadius: BorderRadius.circular(12),
          border: isToday ? Border.all(color: context.colors.primary) : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${day.day}',
              style: context.text.titleSmall?.copyWith(
                color: isSelected ? context.colors.onPrimary : null,
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 5,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 2,
                children: [
                  for (final c in marks.take(4))
                    CircleAvatar(
                      radius: 2.5,
                      backgroundColor: isSelected ? Colors.white : c,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
