import 'package:courseway/core/core.dart';

import '../../domain/course.dart';
import '../../domain/enrolment.dart';
import '../learn_context.dart';
import '../widgets/course_tile.dart';

/// Courses of a learning path in order, with overall progress.
class PathPage extends StatelessWidget {
  const PathPage({super.key, required this.path});

  final LearningPath path;

  Future<void> _start(BuildContext context, List<Course> courses) async {
    for (final course in courses) {
      if (context.read<CollectionCubit<Enrolment>>().byId(course.id) == null) {
        await context.enrol(course);
        if (!context.mounted) return;
      }
    }
    context.toast('Added to your learning');
  }

  @override
  Widget build(BuildContext context) {
    final courses = [for (final id in path.courseIds) ?context.course(id)];
    final enrolments = [for (final c in courses) context.watchEnrolment(c.id)];
    final done = enrolments.where((e) => e?.isCertified ?? false).length;
    final lessons = courses.fold(0, (sum, c) => sum + c.lessons.length);
    final finished = [
      for (final (i, course) in courses.indexed)
        enrolments[i]?.doneIn(course) ?? 0,
    ].fold(0, (a, b) => a + b);
    final isJoined = enrolments.every((e) => e != null);
    return Scaffold(
      appBar: AppBar(title: const Text('Learning path')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(path.title, style: context.text.headlineMedium),
          const SizedBox(height: 8),
          Text(path.description, style: context.text.bodyLarge),
          const SizedBox(height: 18),
          AppCard(
            child: Row(
              spacing: 16,
              children: [
                ProgressRing(
                  value: lessons == 0 ? 0 : finished / lessons,
                  size: 68,
                  thickness: 8,
                  color: context.colors.tertiary,
                  child: Text(
                    Fmt.percent(lessons == 0 ? 0 : finished / lessons),
                    style: context.text.titleSmall,
                  ),
                ),
                Expanded(
                  child: Text(
                    '$finished of $lessons lessons and $done of '
                    '${courses.length} certificates',
                    style: context.text.titleMedium,
                  ),
                ),
              ],
            ),
          ),
          const SectionHeader('In this order'),
          for (final (i, course) in courses.indexed)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 44, right: 12),
                  child: CircleAvatar(
                    radius: 14,
                    backgroundColor: enrolments[i]?.isCertified ?? false
                        ? context.colors.primary
                        : context.colors.outlineVariant,
                    child: enrolments[i]?.isCertified ?? false
                        ? Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: context.colors.onPrimary,
                          )
                        : Text('${i + 1}', style: context.text.labelLarge),
                  ),
                ),
                Expanded(child: CourseTile(course: course)),
              ],
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: FilledButton(
          onPressed: isJoined ? null : () => _start(context, courses),
          child: Text(isJoined ? 'You are on this path' : 'Start this path'),
        ),
      ),
    );
  }
}
