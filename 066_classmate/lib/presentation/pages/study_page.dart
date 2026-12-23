import 'package:classmate/core/core.dart';

import '../../domain/course.dart';
import '../../domain/planner.dart';
import '../../domain/study.dart';
import '../planner_context.dart';
import '../widgets/labeled_value.dart';
import '../widgets/session_tile.dart';
import 'focus_page.dart';

class StudyPage extends StatelessWidget {
  const StudyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final planner = context.watchPlanner();
    final settings = context.settings;
    final start = weekStart(planner.now, firstWeekday: settings.firstWeekday);
    final week = minutesPerDay(planner.sessions, start);
    final total = week.fold(0, (s, m) => s + m);
    final goal = settings.weeklyGoalHours * 60;
    final planned = planner.sessions.where((s) => !s.isDone).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    final done = planner.sessions.where((s) => s.isDone).toList()
      ..sort((a, b) => b.start.compareTo(a.start));
    final today = planner.now.dateOnly.difference(start).inHours / 24;
    return Scaffold(
      appBar: AppBar(title: const Text('Study')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'start_focus',
        onPressed: () => context.push<void>(const FocusPage()),
        icon: const Icon(Icons.play_arrow_rounded),
        label: const Text('Focus'),
      ),
      body: CollectionView<StudySession>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            AppCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(durationLabel(total), style: context.text.displaySmall),
                  Text(
                    total >= goal
                        ? 'this week, goal reached'
                        : 'this week, ${durationLabel(goal - total)} to your goal',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 18),
                  BarChart(
                    height: 140,
                    highlight: today.round(),
                    format: (v) => v == 0 ? '' : durationLabel(v.round()),
                    points: [
                      for (final (i, m) in week.indexed)
                        ChartPoint(
                          Fmt.pattern(
                            'E',
                            DateTime(start.year, start.month, start.day + i),
                          ),
                          m.toDouble(),
                        ),
                    ],
                  ),
                  const Divider(height: 32),
                  FigureRow([
                    (
                      '${studyStreak(planner.sessions, planner.now)}',
                      'day streak',
                    ),
                    ('${done.length}', 'sessions'),
                    (
                      durationLabel(
                        done.isEmpty
                            ? 0
                            : done.fold(0, (s, x) => s + x.minutes) ~/
                                  done.length,
                      ),
                      'average',
                    ),
                  ]),
                ],
              ),
            ),
            if (planned.isNotEmpty) ...[
              const SectionHeader('Planned'),
              for (final s in planned)
                SessionTile(session: s, course: planner.course(s.courseId)),
            ],
            if (done.isNotEmpty) ...[
              const SectionHeader('Time per course'),
              _PerCourse(planner: planner),
              const SectionHeader('History'),
              for (final s in done.take(20))
                SessionTile(session: s, course: planner.course(s.courseId)),
            ],
            if (planner.sessions.isEmpty)
              const EmptyState(
                icon: Icons.timer_outlined,
                title: 'No study time yet',
                message: 'Run a focus session and it is logged here.',
              ),
          ],
        ),
      ),
    );
  }
}

class _PerCourse extends StatelessWidget {
  const _PerCourse({required this.planner});

  final Planner planner;

  @override
  Widget build(BuildContext context) {
    final rows = <(Course, int)>[
      for (final c in planner.courses)
        if (planner.studiedMinutes(c.id) case final m when m > 0) (c, m),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    if (rows.isEmpty) return const SizedBox.shrink();
    final most = rows.first.$2;
    return AppCard(
      child: Column(
        spacing: 14,
        children: [
          for (final (course, minutes) in rows)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        course.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall,
                      ),
                    ),
                    Text(
                      durationLabel(minutes),
                      style: context.text.labelLarge,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: minutes / most,
                    minHeight: 7,
                    color: context.courseTone(course.color),
                    backgroundColor: Color(
                      course.color,
                    ).withValues(alpha: 0.12),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
