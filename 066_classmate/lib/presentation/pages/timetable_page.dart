import 'package:classmate/core/core.dart';

import '../../domain/course.dart';
import '../../domain/planner.dart';
import '../../domain/study.dart';
import '../planner_context.dart';
import '../widgets/lesson_card.dart';
import '../widgets/week_grid.dart';
import '../widgets/week_strip.dart';
import 'course_form_page.dart';
import 'terms_page.dart';

class TimetablePage extends StatefulWidget {
  const TimetablePage({super.key});

  @override
  State<TimetablePage> createState() => _TimetablePageState();
}

class _TimetablePageState extends State<TimetablePage> {
  DateTime _day = DateTime.now().dateOnly;
  bool _week = false;

  void _shift(int days) =>
      setState(() => _day = DateTime(_day.year, _day.month, _day.day + days));

  @override
  Widget build(BuildContext context) {
    final planner = context.watchPlanner();
    final start = weekStart(_day, firstWeekday: context.settings.firstWeekday);
    final days = [
      for (var i = 0; i < 7; i++)
        DateTime(start.year, start.month, start.day + i),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Timetable'),
        actions: [
          TextButton(
            onPressed: () => setState(() => _day = DateTime.now().dateOnly),
            child: const Text('Today'),
          ),
          IconButton(
            tooltip: 'Terms and breaks',
            onPressed: () => context.push<void>(const TermsPage()),
            icon: const Icon(Icons.date_range_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_course',
        onPressed: () => context.push<void>(const CourseFormPage()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Course'),
      ),
      body: CollectionView<Course>(
        empty: EmptyState(
          icon: Icons.calendar_view_week_rounded,
          title: 'Build your timetable',
          message: 'Add your first course with its weekly lessons.',
          actionLabel: 'Add course',
          onAction: () => context.push<void>(const CourseFormPage()),
        ),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          children: [
            Row(
              children: [
                Expanded(
                  child: SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: false, label: Text('Day')),
                      ButtonSegment(value: true, label: Text('Week')),
                    ],
                    selected: {_week},
                    onSelectionChanged: (s) => setState(() => _week = s.first),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Previous week',
                  onPressed: () => _shift(-7),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                IconButton(
                  tooltip: 'Next week',
                  onPressed: () => _shift(7),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (_week)
              WeekGrid(
                days: days,
                lessons: [for (final d in days) planner.lessonsOn(d)],
                now: planner.now,
                onDayTap: (d) => setState(() {
                  _day = d;
                  _week = false;
                }),
              )
            else ...[
              WeekStrip(
                days: days,
                selected: _day,
                planner: planner,
                onSelected: (d) => setState(() => _day = d),
              ),
              const SizedBox(height: 18),
              _DayAgenda(planner: planner, day: _day),
            ],
          ],
        ),
      ),
    );
  }
}

class _DayAgenda extends StatelessWidget {
  const _DayAgenda({required this.planner, required this.day});

  final Planner planner;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final lessons = planner.lessonsOn(day);
    if (lessons.isEmpty) {
      final pause = planner.breakOn(day);
      final inTerm = planner.term?.contains(day) ?? false;
      return EmptyState(
        icon: pause != null
            ? Icons.beach_access_rounded
            : Icons.wb_sunny_outlined,
        title: pause?.name ?? (inTerm ? 'No classes' : 'Outside the term'),
        message: pause != null
            ? 'Lessons resume ${Fmt.weekday(DateTime(pause.end.year, pause.end.month, pause.end.day + 1))}.'
            : inTerm
            ? 'Nothing scheduled for this day.'
            : 'Term dates decide when lessons appear.',
      );
    }
    final minutes = lessons.fold(0, (s, l) => s + l.meeting.duration);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(Fmt.pattern('EEEE, d MMMM', day), style: context.text.titleLarge),
        const SizedBox(height: 2),
        Text(
          '${lessons.length} ${lessons.length == 1 ? 'class' : 'classes'}, ${durationLabel(minutes)}',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        for (final (i, l) in lessons.indexed) ...[
          if (i > 0 && l.start.difference(lessons[i - 1].end).inMinutes >= 15)
            _BreakRow(
              minutes: l.start.difference(lessons[i - 1].end).inMinutes,
            ),
          LessonCard(
            lesson: l,
            now: planner.now,
            presence: planner.presenceIn(l),
          ),
        ],
      ],
    );
  }
}

class _BreakRow extends StatelessWidget {
  const _BreakRow({required this.minutes});

  final int minutes;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(56, 0, 0, 10),
    child: Row(
      spacing: 6,
      children: [
        Icon(
          Icons.coffee_outlined,
          size: 15,
          color: context.colors.onSurfaceVariant,
        ),
        Text(
          '${durationLabel(minutes)} free',
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
