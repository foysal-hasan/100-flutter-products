import 'package:courseway/core/core.dart';

import '../../domain/course.dart';
import '../../domain/enrolment.dart';
import '../pages/certificate_page.dart';
import '../pages/lesson_page.dart';
import '../pages/project_page.dart';
import '../pages/quiz_page.dart';

enum _StepState { done, open, locked }

/// Lessons, project, quiz and certificate as one ordered list. The first
/// lesson can be read before enrolling.
class Curriculum extends StatelessWidget {
  const Curriculum({super.key, required this.course, required this.enrolment});

  final Course course;
  final Enrolment? enrolment;

  @override
  Widget build(BuildContext context) {
    final e = enrolment;
    final stage = e?.stage(course);
    final lessonsDone = stage != null && stage != CourseStage.learning;
    final submitted = e?.project.isSubmitted ?? false;
    return Card(
      child: Column(
        children: [
          for (final (i, lesson) in course.lessons.indexed)
            _Step(
              title: lesson.title,
              detail: e == null && i == 0
                  ? '${lesson.minutes} min, free preview'
                  : '${lesson.minutes} min',
              state: e?.completed.containsKey(lesson.id) ?? false
                  ? _StepState.done
                  : (e == null ? i == 0 : e.isLessonOpen(course, i))
                  ? _StepState.open
                  : _StepState.locked,
              lockedReason: e == null
                  ? 'Enrol to read all lessons.'
                  : 'Finish the lesson before this one first.',
              onOpen: () => context.push<void>(
                LessonPage(courseId: course.id, lessonId: lesson.id),
              ),
            ),
          _Step(
            title: 'Project: ${course.project.title}',
            detail: submitted
                ? 'Handed in ${Fmt.dayMonth(e!.project.submittedAt!)}'
                : 'Apply what you learned',
            icon: Icons.design_services_rounded,
            state: submitted
                ? _StepState.done
                : lessonsDone
                ? _StepState.open
                : _StepState.locked,
            lockedReason: 'Finish all lessons first.',
            onOpen: () => context.push<void>(ProjectPage(courseId: course.id)),
          ),
          _Step(
            title: 'Final quiz',
            detail: e?.bestScore == null
                ? '${course.quiz.length} questions, '
                      '${Fmt.percent(passMark)} to pass'
                : 'Best result ${Fmt.percent(e!.bestScore!)}',
            icon: Icons.quiz_rounded,
            state: e?.isCertified ?? false
                ? _StepState.done
                : stage == CourseStage.quiz
                ? _StepState.open
                : _StepState.locked,
            lockedReason: 'Hand in the project first.',
            onOpen: () => context.push<void>(QuizPage(courseId: course.id)),
          ),
          if (e?.isCertified ?? false)
            _Step(
              title: 'Certificate',
              detail: 'Issued ${Fmt.date(e!.certifiedAt!)}',
              icon: Icons.workspace_premium_rounded,
              state: _StepState.done,
              lockedReason: '',
              onOpen: () =>
                  context.push<void>(CertificatePage(courseId: course.id)),
            ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.title,
    required this.detail,
    required this.state,
    required this.lockedReason,
    required this.onOpen,
    this.icon = Icons.article_outlined,
  });

  final String title;
  final String detail;
  final _StepState state;
  final String lockedReason;
  final VoidCallback onOpen;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final isLocked = state == _StepState.locked;
    final muted = context.colors.onSurfaceVariant;
    return ListTile(
      onTap: isLocked ? () => context.toast(lockedReason) : onOpen,
      leading: Icon(
        state == _StepState.done ? Icons.check_circle_rounded : icon,
        color: isLocked ? muted : context.colors.primary,
      ),
      title: Text(
        title,
        style: context.text.titleSmall?.copyWith(
          fontSize: 15,
          color: isLocked ? muted : null,
        ),
      ),
      subtitle: Text(detail),
      trailing: Icon(
        isLocked ? Icons.lock_outline_rounded : Icons.chevron_right_rounded,
        size: 20,
        color: muted,
      ),
    );
  }
}
