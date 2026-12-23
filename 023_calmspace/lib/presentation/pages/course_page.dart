import 'package:calmspace/core/core.dart';

import '../../domain/course.dart';
import '../../domain/practice_plan.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/course_card.dart';
import '../widgets/scene_art.dart';
import 'player_page.dart';

class CoursePage extends StatelessWidget {
  const CoursePage({super.key, required this.courseId});

  final String courseId;

  void _open(BuildContext context, CourseProgress progress, int index) {
    switch (progress.status(index)) {
      case LessonStatus.done || LessonStatus.open:
        context.push<void>(
          PlayerPage(plan: PracticePlan.lesson(progress.course, index)),
        );
      case LessonStatus.tomorrow:
        context.toast('Let the last lesson settle. This one opens tomorrow.');
      case LessonStatus.locked:
        context.toast('Finish lesson $index first');
    }
  }

  @override
  Widget build(BuildContext context) {
    final course = context.watch<CollectionCubit<Course>>().byId(courseId);
    if (course == null) return Scaffold(appBar: AppBar());
    final progress = CourseProgress(
      course,
      context.watchSittings(),
      DateTime.now(),
    );
    final next = progress.next;
    final minutes = course.lessons.fold<int>(0, (s, l) => s + l.minutes);
    final canStart = next != null && progress.status(next) == LessonStatus.open;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          SizedBox(
            height: 180,
            child: SceneArt(
              color: Color(course.color),
              seed: course.title.length,
              night: course.title.contains('Sleep'),
              radius: 30,
            ),
          ),
          const SizedBox(height: Gap.lg),
          Text(course.title, style: context.text.headlineMedium),
          const SizedBox(height: Gap.xs),
          Text(
            '${course.lessons.length} lessons · $minutes min · ${course.guide}',
            style: context.text.titleSmall?.copyWith(
              color: context.colors.primary,
            ),
          ),
          const SizedBox(height: Gap.md),
          Text(course.summary, style: context.text.bodyLarge),
          const SizedBox(height: Gap.lg),
          LessonDots(progress),
          const SizedBox(height: Gap.sm),
          for (final (i, lesson) in course.lessons.indexed)
            _LessonRow(
              index: i,
              lesson: lesson,
              status: progress.status(i),
              onTap: () => _open(context, progress, i),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: canStart ? () => _open(context, progress, next) : null,
          child: Text(
            next == null
                ? 'Course finished'
                : canStart
                ? '${progress.started ? 'Continue' : 'Start'} with lesson ${next + 1}'
                : 'Lesson ${next + 1} opens tomorrow',
          ),
        ),
      ),
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({
    required this.index,
    required this.lesson,
    required this.status,
    required this.onTap,
  });

  final int index;
  final Lesson lesson;
  final LessonStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted =
        status == LessonStatus.locked || status == LessonStatus.tomorrow;
    final tone = muted ? context.colors.onSurfaceVariant : null;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: status == LessonStatus.done
            ? context.colors.primary
            : context.colors.primary.withValues(alpha: 0.12),
        child: switch (status) {
          LessonStatus.done => Icon(
            Icons.check_rounded,
            color: context.colors.onPrimary,
          ),
          LessonStatus.open => Text(
            '${index + 1}',
            style: context.text.titleMedium?.copyWith(
              color: context.colors.primary,
            ),
          ),
          _ => Icon(
            status == LessonStatus.tomorrow
                ? Icons.schedule_rounded
                : Icons.lock_outline_rounded,
            size: 18,
            color: context.colors.onSurfaceVariant,
          ),
        },
      ),
      title: Text(
        lesson.title,
        style: context.text.titleMedium?.copyWith(color: tone),
      ),
      subtitle: Text(
        status == LessonStatus.tomorrow
            ? 'Opens tomorrow'
            : '${lesson.minutes} min',
      ),
      trailing: status == LessonStatus.done
          ? const Icon(Icons.replay_rounded, size: 20)
          : null,
    );
  }
}
