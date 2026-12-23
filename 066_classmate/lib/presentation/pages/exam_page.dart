import 'package:classmate/core/core.dart';

import '../../domain/exam.dart';
import '../../domain/study.dart';
import '../planner_context.dart';
import '../widgets/labeled_value.dart';
import '../widgets/session_tile.dart';
import '../widgets/topic_list.dart';
import 'course_page.dart';
import 'exam_form_page.dart';

class ExamPage extends StatelessWidget {
  const ExamPage({super.key, required this.examId});

  final String examId;

  Future<void> _plan(BuildContext context, Exam exam) async {
    final cubit = context.read<CollectionCubit<StudySession>>();
    final plan = planRevision(exam, DateTime.now());
    if (plan.isEmpty) {
      context.toast(
        exam.topics.isEmpty
            ? 'Add topics first'
            : 'Every topic is already revised',
      );
      return;
    }
    final open = cubit.items.where((s) => s.examId == exam.id && !s.isDone);
    if (open.isNotEmpty) {
      final ok = await context.confirm(
        title: 'Replace the plan?',
        message: 'The ${open.length} open sessions of this exam are replaced.',
        action: 'Replace',
      );
      if (!ok) return;
      for (final s in open.toList()) {
        await cubit.remove(s.id);
      }
    }
    for (final s in plan) {
      await cubit.add(s);
    }
    if (context.mounted) {
      context.toast('${plan.length} study sessions planned');
    }
  }

  @override
  Widget build(BuildContext context) {
    final planner = context.watchPlanner();
    final exam = planner.exams.where((e) => e.id == examId).firstOrNull;
    if (exam == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.quiz_outlined,
          title: 'Exam deleted',
        ),
      );
    }
    final course = planner.course(exam.courseId);
    final tone = Color(course?.color ?? 0xFF64748B);
    final isPast = exam.isPast(planner.now);
    final days = exam.daysUntil(planner.now);
    final sessions = planner.sessions.where((s) => s.examId == examId).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    return Scaffold(
      appBar: AppBar(
        title: Text(course?.code ?? 'Exam'),
        actions: [
          IconButton(
            tooltip: 'Edit exam',
            onPressed: () => context.push<void>(ExamFormPage(exam: exam)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete exam',
            onPressed: () {
              context
                ..removeWithUndo(exam, 'Exam deleted')
                ..pop<void>();
            },
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Material(
            color: tone,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: course == null
                  ? null
                  : () => context.push<void>(CoursePage(courseId: course.id)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isPast
                          ? 'Finished'
                          : switch (days) {
                              0 => 'Today',
                              1 => 'Tomorrow',
                              _ => '$days days to go',
                            },
                      style: context.text.displaySmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${course?.name ?? 'Course'}, ${exam.title}',
                      style: context.text.titleMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    Divider(
                      height: 32,
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                    FigureRow([
                      (Fmt.dayMonth(exam.start), Fmt.time(exam.start)),
                      (durationLabel(exam.duration), 'length'),
                      (exam.seat.isEmpty ? '--' : exam.seat, exam.room),
                    ], onDark: true),
                  ],
                ),
              ),
            ),
          ),
          SectionHeader('Topics, ${Fmt.percent(exam.readiness)} revised'),
          TopicList(
            topics: exam.topics,
            color: context.courseTone(course?.color),
            addHint: 'Add a topic',
            onChanged: (t) => context.read<CollectionCubit<Exam>>().update(
              exam.withTopics(t),
            ),
          ),
          if (!isPast) ...[
            const SectionHeader('Revision plan'),
            if (sessions.isEmpty)
              Text(
                'Spread the open topics over the days that are left, with a full review the day before.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            for (final s in sessions) SessionTile(session: s, course: course),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: days < 1 ? null : () => _plan(context, exam),
              icon: const Icon(Icons.auto_awesome_motion_rounded),
              label: Text(sessions.isEmpty ? 'Plan my revision' : 'Plan again'),
            ),
          ],
        ],
      ),
    );
  }
}
