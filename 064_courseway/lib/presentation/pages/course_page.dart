import 'package:courseway/core/core.dart';

import '../../domain/course.dart';
import '../../domain/enrolment.dart';
import '../learn_context.dart';
import '../widgets/community_preview.dart';
import '../widgets/course_cover.dart';
import '../widgets/course_tile.dart';
import '../widgets/curriculum.dart';
import 'certificate_page.dart';
import 'explore_page.dart' show SaveButton;
import 'lesson_page.dart';
import 'project_page.dart';
import 'quiz_page.dart';
import 'teacher_page.dart';

class CoursePage extends StatelessWidget {
  const CoursePage({super.key, required this.courseId});

  final String courseId;

  Future<void> _enrol(BuildContext context, Course course) async {
    await context.enrol(course);
    if (context.mounted) {
      context.toast('${course.title} added to your study plan');
    }
  }

  Future<void> _leave(BuildContext context, Enrolment enrolment) async {
    final sure = await context.confirm(
      title: 'Leave this course?',
      message: 'Your progress is removed. Notes are kept.',
      action: 'Leave',
    );
    if (!sure || !context.mounted) return;
    final enrolments = context.read<CollectionCubit<Enrolment>>();
    await enrolments.remove(enrolment.id);
    if (context.mounted) {
      showUndo(context, 'You left the course', () => enrolments.add(enrolment));
    }
  }

  (String, VoidCallback) _action(
    BuildContext context,
    Course course,
    Enrolment? enrolment,
  ) {
    if (enrolment == null) {
      return ('Enrol for free', () => _enrol(context, course));
    }
    return switch (enrolment.stage(course)) {
      CourseStage.learning => (
        enrolment.completed.isEmpty ? 'Start learning' : 'Continue learning',
        () => context.push<void>(
          LessonPage(
            courseId: courseId,
            lessonId: enrolment.nextLesson(course)!.id,
          ),
        ),
      ),
      CourseStage.project => (
        'Open the project',
        () => context.push<void>(ProjectPage(courseId: courseId)),
      ),
      CourseStage.quiz => (
        'Take the final quiz',
        () => context.push<void>(QuizPage(courseId: courseId)),
      ),
      CourseStage.certified => (
        'View certificate',
        () => context.push<void>(CertificatePage(courseId: courseId)),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final course = context.watch<CollectionCubit<Course>>().byId(courseId);
    if (course == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.menu_book_rounded,
          title: 'This course is no longer available',
        ),
      );
    }
    final enrolment = context.watchEnrolment(courseId);
    final (label, action) = _action(context, course, enrolment);
    final teacher = context.teacherOf(course);
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (enrolment != null && !enrolment.isCertified) ...[
            IconButton(
              tooltip: enrolment.isFocus ? 'Remove focus' : 'Focus this course',
              onPressed: () =>
                  context.setFocus(courseId, isFocus: !enrolment.isFocus),
              icon: Icon(
                enrolment.isFocus
                    ? Icons.center_focus_strong_rounded
                    : Icons.center_focus_weak_rounded,
                color: enrolment.isFocus ? context.colors.tertiary : null,
              ),
            ),
            IconButton(
              tooltip: 'Leave course',
              onPressed: () => _leave(context, enrolment),
              icon: const Icon(Icons.logout_rounded),
            ),
          ],
          SaveButton(course: course),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: FilledButton(onPressed: action, child: Text(label)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 18,
            children: [
              CourseCover(course: course, width: 116, height: 148),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    Text(
                      course.title,
                      style: context.text.headlineSmall?.copyWith(height: 1.15),
                    ),
                    RatingLine(course: course),
                    Text(
                      '${course.level.label}, ${course.lessons.length} lessons, '
                      '${course.minutes} min',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      'Updated ${Fmt.date(course.updatedAt)}',
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            course.about,
            style: context.text.bodyLarge?.copyWith(height: 1.5),
          ),
          if (teacher != null) ...[
            const SizedBox(height: 14),
            AppCard(
              padding: const EdgeInsets.all(12),
              onTap: () => context.push<void>(TeacherPage(teacher: teacher)),
              child: Row(
                spacing: 12,
                children: [
                  Avatar(teacher.name, size: 44),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(teacher.name, style: context.text.titleSmall),
                        Text(
                          teacher.role,
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ],
          if (enrolment == null) ...[
            const SectionHeader('You will be able to'),
            for (final outcome in course.outcomes)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 10,
                  children: [
                    Icon(
                      Icons.check_rounded,
                      size: 20,
                      color: context.colors.primary,
                    ),
                    Expanded(
                      child: Text(outcome, style: context.text.bodyLarge),
                    ),
                  ],
                ),
              ),
          ],
          SectionHeader(
            enrolment == null
                ? 'Curriculum'
                : '${enrolment.doneIn(course)} of ${course.lessons.length} '
                      'lessons done',
          ),
          Curriculum(course: course, enrolment: enrolment),
          CommunityPreview(course: course),
        ],
      ),
    );
  }
}
