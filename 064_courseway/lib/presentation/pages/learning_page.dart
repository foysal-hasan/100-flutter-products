import 'package:courseway/core/core.dart';

import '../../domain/course.dart';
import '../../domain/enrolment.dart';
import '../learn_context.dart';
import '../widgets/course_tile.dart';
import '../widgets/inbox_button.dart';

/// Enrolled courses grouped by what is left to do.
class LearningPage extends StatelessWidget {
  const LearningPage({super.key});

  @override
  Widget build(BuildContext context) {
    final learning = context.watchLearning;
    final plan = context.watchPlan;
    List<(Course, Enrolment)> at(Set<CourseStage> stages) =>
        learning.where((c) => stages.contains(c.$2.stage(c.$1))).toList();
    final reading = at({CourseStage.learning})
      ..sort((a, b) => (b.$2.isFocus ? 1 : 0) - (a.$2.isFocus ? 1 : 0));
    final finishing = at({CourseStage.project, CourseStage.quiz});
    final certified = at({CourseStage.certified});
    final saved = [
      for (final id in context.watchProfile.saved)
        if (context.course(id) case final course?
            when learning.every((c) => c.$1.id != id))
          course,
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('My learning'),
        actions: const [InboxButton()],
      ),
      body: learning.isEmpty && saved.isEmpty
          ? EmptyState(
              icon: Icons.menu_book_rounded,
              title: 'Pick your first course',
              message: 'Most take less than half an hour.',
              actionLabel: 'Explore courses',
              onAction: () => AppShell.goTo(context, 0),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                if (reading.isNotEmpty)
                  const SectionHeader(
                    'In progress',
                    padding: EdgeInsets.only(bottom: 12),
                  ),
                for (final (course, enrolment) in reading) ...[
                  CourseTile(
                    course: course,
                    trailing: enrolment.isFocus
                        ? Tooltip(
                            message: 'Focus course',
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Icon(
                                Icons.center_focus_strong_rounded,
                                color: context.colors.tertiary,
                              ),
                            ),
                          )
                        : null,
                  ),
                  if (plan.finishOf(course.id) case final date?)
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 14),
                      child: Text(
                        'Last lesson planned for ${Fmt.weekday(date)}',
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
                if (finishing.isNotEmpty) ...[
                  const SectionHeader('Nearly there'),
                  for (final (course, enrolment) in finishing)
                    CourseTile(
                      course: course,
                      trailing: Pill(
                        enrolment.stage(course) == CourseStage.quiz
                            ? 'Quiz'
                            : 'Project',
                        color: context.colors.tertiary,
                      ),
                    ),
                ],
                if (certified.isNotEmpty) ...[
                  const SectionHeader('Completed'),
                  for (final (course, _) in certified)
                    CourseTile(course: course),
                ],
                if (saved.isNotEmpty) ...[
                  const SectionHeader('Saved for later'),
                  for (final course in saved) CourseTile(course: course),
                ],
              ],
            ),
    );
  }
}
