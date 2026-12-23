import 'package:classmate/core/core.dart';

import '../../domain/planner.dart';
import '../../domain/study.dart';
import '../../domain/term.dart';
import '../planner_context.dart';
import '../widgets/assignment_tile.dart';
import '../widgets/exam_tile.dart';
import '../widgets/next_lesson_card.dart';
import 'calendar_page.dart';
import 'exams_page.dart';
import 'inbox_page.dart';
import 'planner_settings_page.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) {
    final planner = context.watchPlanner();
    final now = planner.now;
    final user = context.select((AccountCubit c) => c.state.user);
    final hour = now.hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 18
        ? 'Good afternoon'
        : 'Good evening';
    final urgent = planner.openAssignments
        .where(
          (a) => !a.due.dateOnly.isAfter(
            DateTime(now.year, now.month, now.day + 1),
          ),
        )
        .toList();
    final exams = planner.upcomingExams.take(2).toList();
    final unread = context.unreadNotices;
    return Scaffold(
      appBar: AppBar(
        title: Text(Fmt.pattern('EEEE, d MMMM', now)),
        titleTextStyle: context.text.titleSmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
        actions: [
          IconButton(
            tooltip: 'Inbox',
            onPressed: () => context.push<void>(const InboxPage()),
            icon: Badge.count(
              count: unread,
              isLabelVisible: unread > 0,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Calendar',
            onPressed: () => context.push<void>(const CalendarPage()),
            icon: const Icon(Icons.calendar_month_outlined),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const PlannerSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: CollectionView<Term>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            Text(
              '$greeting, ${user?.name.split(' ').first ?? 'there'}',
              style: context.text.headlineMedium,
            ),
            const SizedBox(height: 16),
            NextLessonCard(planner: planner),
            const SizedBox(height: 12),
            _Overview(planner: planner),
            SectionHeader(
              'Needs attention',
              actionLabel: 'All tasks',
              onAction: () => AppShell.goTo(context, 2),
            ),
            if (urgent.isEmpty)
              const _AllClear()
            else
              for (final a in urgent)
                AssignmentTile(
                  assignment: a,
                  course: planner.course(a.courseId),
                ),
            SectionHeader(
              'Upcoming exams',
              actionLabel: 'See all',
              onAction: () => context.push<void>(const ExamsPage()),
              padding: const EdgeInsets.only(top: 14, bottom: 12),
            ),
            if (exams.isEmpty)
              Text(
                'No exams scheduled.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            for (final e in exams)
              ExamTile(exam: e, course: planner.course(e.courseId)),
          ],
        ),
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.planner});

  final Planner planner;

  @override
  Widget build(BuildContext context) {
    final settings = context.settings;
    final start = weekStart(planner.now, firstWeekday: settings.firstWeekday);
    final studied = minutesPerDay(
      planner.sessions,
      start,
    ).fold(0, (s, m) => s + m);
    final goal = settings.weeklyGoalHours * 60;
    final gpa = planner.term == null ? null : planner.gpaIn(planner.term!);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _OverviewCard(
              progress: goal == 0 ? 0 : studied / goal,
              value: durationLabel(studied),
              label: 'studied of ${settings.weeklyGoalHours}h this week',
              color: context.colors.primary,
              onTap: () => AppShell.goTo(context, 4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _OverviewCard(
              progress: (gpa ?? 0) / 4,
              value: gpa?.toStringAsFixed(2) ?? '--',
              label:
                  'term GPA, target ${settings.targetGpa.toStringAsFixed(1)}',
              color: context.colors.tertiary,
              onTap: () => AppShell.goTo(context, 3),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.progress,
    required this.value,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final double progress;
  final String value;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(14),
    onTap: onTap,
    child: Row(
      children: [
        ProgressRing(value: progress, size: 42, thickness: 6, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(value, style: context.text.titleLarge),
              ),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _AllClear extends StatelessWidget {
  const _AllClear();

  @override
  Widget build(BuildContext context) => AppCard(
    child: Row(
      children: [
        Icon(Icons.task_alt_rounded, color: context.colors.primary),
        const SizedBox(width: 12),
        const Expanded(child: Text('Nothing is due today or tomorrow.')),
      ],
    ),
  );
}
