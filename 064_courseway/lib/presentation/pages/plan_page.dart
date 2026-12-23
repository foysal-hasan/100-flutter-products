import 'package:courseway/core/core.dart';

import '../../domain/study_log.dart';
import '../../domain/study_plan.dart';
import '../learn_context.dart';
import '../widgets/course_cover.dart';
import '../widgets/inbox_button.dart';
import '../widgets/rhythm_editor.dart';
import 'lesson_page.dart';

/// Upcoming study days, computed from the rhythm and the open lessons.
class PlanPage extends StatelessWidget {
  const PlanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final plan = context.watchPlan;
    final rhythm = plan.rhythm;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Study plan'),
        actions: [
          IconButton(
            tooltip: 'Change study days',
            onPressed: () => context.sheet<void>((_) => const _RhythmSheet()),
            icon: const Icon(Icons.edit_calendar_outlined),
          ),
          const InboxButton(),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          _WeekCard(stats: context.watchStats, rhythm: rhythm),
          if (rhythm.weekdays.isEmpty)
            EmptyState(
              icon: Icons.event_busy_rounded,
              title: 'No study days chosen',
              message: 'Pick at least one day to get a plan.',
              actionLabel: 'Choose days',
              onAction: () => context.sheet<void>((_) => const _RhythmSheet()),
            )
          else if (plan.days.isEmpty)
            EmptyState(
              icon: Icons.event_available_rounded,
              title: 'Every lesson is done',
              message: 'Enrol in a course and its lessons are planned here.',
              actionLabel: 'Explore courses',
              onAction: () => AppShell.goTo(context, 0),
            ),
          for (final day in plan.days.take(12)) _DayCard(day: day),
        ],
      ),
    );
  }
}

class _RhythmSheet extends StatelessWidget {
  const _RhythmSheet();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Your study rhythm', style: context.text.titleLarge),
      const SizedBox(height: 4),
      Text(
        'The plan updates at once. Missed days move forward by themselves.',
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 18),
      const WeekdayPicker(),
      const SizedBox(height: 18),
      const MinutesPicker(),
      const SizedBox(height: 20),
      FilledButton(
        onPressed: () => context.pop<void>(),
        child: const Text('Done'),
      ),
    ],
  );
}

/// Minutes per day of the running week against the goal.
class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.stats, required this.rhythm});

  final StudyStats stats;
  final StudyRhythm rhythm;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final monday = mondayOf(now);
    final done = stats.minutesInWeek(now);
    final goal = rhythm.weeklyMinutes;
    final streak = stats.weekStreak(now, goal);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  goal == 0
                      ? '$done min this week'
                      : '$done of $goal min this week',
                  style: context.text.titleMedium,
                ),
              ),
              if (streak > 0)
                Pill(
                  streak == 1 ? '1 week' : '$streak weeks',
                  icon: Icons.local_fire_department_rounded,
                  color: context.colors.tertiary,
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: _WeekDay(
                    date: daysBefore(monday, -i),
                    minutes: stats.minutesOn(daysBefore(monday, -i)),
                    isStudyDay: rhythm.weekdays.contains(i + 1),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeekDay extends StatelessWidget {
  const _WeekDay({
    required this.date,
    required this.minutes,
    required this.isStudyDay,
  });

  final DateTime date;
  final int minutes;
  final bool isStudyDay;

  @override
  Widget build(BuildContext context) {
    final isToday = date.isSameDay(DateTime.now());
    final hasStudied = minutes > 0;
    return Column(
      spacing: 6,
      children: [
        Text(
          Fmt.pattern('E', date).substring(0, 1),
          style: context.text.labelMedium?.copyWith(
            color: isToday
                ? context.colors.primary
                : context.colors.onSurfaceVariant,
            fontWeight: isToday ? FontWeight.w800 : null,
          ),
        ),
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: hasStudied ? context.colors.primary : null,
            border: isStudyDay && !hasStudied
                ? Border.all(color: context.colors.primary, width: 1.5)
                : null,
          ),
          child: Text(
            hasStudied ? '$minutes' : '${date.day}',
            style: context.text.labelLarge?.copyWith(
              color: hasStudied
                  ? context.colors.onPrimary
                  : isStudyDay
                  ? null
                  : context.colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.day});

  final PlannedDay day;

  String _label(DateTime now) => day.date.isSameDay(now)
      ? 'Today'
      : day.date.isSameDay(daysBefore(now, -1))
      ? 'Tomorrow'
      : Fmt.weekday(day.date);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(2, 22, 2, 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                _label(DateTime.now()),
                style: context.text.titleMedium,
              ),
            ),
            Text(
              '${day.minutes} min',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      Card(
        child: Column(
          children: [
            for (final (i, item) in day.lessons.indexed) ...[
              if (i > 0) const Divider(indent: 66),
              ListTile(
                onTap: () => context.push<void>(
                  LessonPage(
                    courseId: item.course.id,
                    lessonId: item.lesson.id,
                  ),
                ),
                leading: CourseCover(
                  course: item.course,
                  width: 34,
                  height: 44,
                ),
                title: Text(item.lesson.title),
                subtitle: Text(item.course.title),
                trailing: Text('${item.lesson.minutes} min'),
              ),
            ],
          ],
        ),
      ),
    ],
  );
}
