import 'package:classmate/core/core.dart';

import '../../domain/attendance.dart';
import '../../domain/course.dart';
import '../planner_context.dart';
import '../widgets/lesson_card.dart';

class AttendancePage extends StatelessWidget {
  const AttendancePage({super.key, required this.courseId});

  final String courseId;

  void _mark(BuildContext context, Lesson lesson, Presence presence) {
    final cubit = context.read<CollectionCubit<AttendanceMark>>();
    final mark = AttendanceMark(
      id: lesson.key,
      courseId: courseId,
      start: lesson.start,
      presence: presence,
    );
    cubit.byId(mark.id) == null ? cubit.add(mark) : cubit.update(mark);
  }

  @override
  Widget build(BuildContext context) {
    final planner = context.watchPlanner();
    final course = planner.course(courseId);
    if (course == null) return Scaffold(appBar: AppBar());
    final summary = planner.attendanceOf(courseId);
    final minimum = context.settings.minimumAttendance;
    final lessons = planner.pastLessons(course);
    final low = summary.isBelow(minimum);
    final tone = low ? context.colors.error : context.courseTone(course.color);
    final recovery = summary.recovery(minimum);
    final spare = summary.skippable(minimum);
    return Scaffold(
      appBar: AppBar(title: Text('${course.name} attendance')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          AppCard(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                ProgressRing(
                  value: summary.rate ?? 0,
                  size: 104,
                  thickness: 11,
                  color: tone,
                  child: Text(
                    summary.rate == null ? '--' : Fmt.percent(summary.rate!),
                    style: context.text.titleLarge,
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        low
                            ? recovery == null
                                  ? 'Below your minimum'
                                  : 'Attend the next $recovery'
                            : spare == 0
                            ? 'No absences left'
                            : '$spare ${spare == 1 ? 'absence' : 'absences'} left',
                        style: context.text.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        low
                            ? 'to get back to the $minimum% minimum.'
                            : 'before you drop below $minimum%.',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${summary.attended} of ${summary.counted} lessons attended',
                        style: context.text.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SectionHeader('Lessons'),
          if (lessons.isEmpty)
            const EmptyState(
              icon: Icons.how_to_reg_outlined,
              title: 'No lessons yet',
              message: 'Past lessons appear here so you can mark them.',
            )
          else
            Card(
              child: Column(
                children: [
                  for (final (i, l) in lessons.indexed) ...[
                    if (i > 0) const Divider(indent: 16),
                    _LessonRow(
                      lesson: l,
                      presence: planner.presenceIn(l),
                      onMark: (p) => _mark(context, l, p),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({
    required this.lesson,
    required this.presence,
    required this.onMark,
  });

  final Lesson lesson;
  final Presence? presence;
  final ValueChanged<Presence> onMark;

  @override
  Widget build(BuildContext context) => PopupMenuButton<Presence>(
    tooltip: 'Change attendance',
    initialValue: presence,
    onSelected: onMark,
    itemBuilder: (context) => [
      for (final p in Presence.values)
        PopupMenuItem(
          value: p,
          child: Row(
            spacing: 12,
            children: [
              Icon(
                PresencePill.iconOf(p),
                size: 20,
                color: PresencePill.colorOf(context, p),
              ),
              Text(p.label),
            ],
          ),
        ),
    ],
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(Fmt.weekday(lesson.date), style: context.text.titleSmall),
                Text(
                  '${clockLabel(lesson.meeting.startMinute)}, ${lesson.room}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (presence == null)
            const Pill('Mark', icon: Icons.edit_outlined)
          else
            PresencePill(presence!),
          const SizedBox(width: 6),
          Icon(
            Icons.expand_more_rounded,
            size: 18,
            color: context.colors.onSurfaceVariant,
          ),
        ],
      ),
    ),
  );
}
