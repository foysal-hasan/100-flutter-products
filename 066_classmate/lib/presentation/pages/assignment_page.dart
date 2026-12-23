import 'package:classmate/core/core.dart';

import '../../domain/assignment.dart';
import '../../domain/exam.dart';
import '../planner_context.dart';
import '../widgets/topic_list.dart';
import 'assignment_form_page.dart';
import 'course_page.dart';
import 'focus_page.dart';

class AssignmentPage extends StatelessWidget {
  const AssignmentPage({super.key, required this.assignmentId});

  final String assignmentId;

  @override
  Widget build(BuildContext context) {
    final planner = context.watchPlanner();
    final task = planner.assignments
        .where((a) => a.id == assignmentId)
        .firstOrNull;
    if (task == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.delete_outline_rounded,
          title: 'Task deleted',
        ),
      );
    }
    final course = planner.course(task.courseId);
    final tone = context.courseTone(course?.color);
    final late = task.isOverdue(planner.now);
    void saveSteps(List<Topic> steps) => context
        .read<CollectionCubit<Assignment>>()
        .update(task.copyWith(steps: steps));
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit task',
            onPressed: () =>
                context.push<void>(AssignmentFormPage(assignment: task)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete task',
            onPressed: () {
              context
                ..removeWithUndo(task, 'Task deleted')
                ..pop<void>();
            },
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: course == null
                    ? null
                    : () => context.push<void>(
                        FocusPage(courseId: course.id, title: task.title),
                      ),
                icon: const Icon(Icons.timer_outlined),
                label: const Text('Focus'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: FilledButton(
                onPressed: () => context.toggleTask(task),
                child: Text(task.isDone ? 'Reopen task' : 'Mark as done'),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              borderRadius: BorderRadius.circular(99),
              onTap: course == null
                  ? null
                  : () => context.push<void>(CoursePage(courseId: course.id)),
              child: Pill(
                course?.name ?? 'No course',
                color: tone,
                icon: Icons.menu_book_rounded,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(task.title, style: context.text.headlineMedium),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              children: [
                _Detail(
                  Icons.event_rounded,
                  Fmt.pattern('EEEE, d MMMM', task.due),
                  task.isDone ? 'Completed' : dueLabel(task.due, planner.now),
                  tone: late ? context.colors.error : null,
                ),
                const Divider(height: 24),
                _Detail(
                  Icons.flag_outlined,
                  '${task.priority.label} priority',
                  task.repeatWeeks == 0
                      ? 'Does not repeat'
                      : task.repeatWeeks == 1
                      ? 'Repeats every week'
                      : 'Repeats every ${task.repeatWeeks} weeks',
                ),
              ],
            ),
          ),
          if (task.notes.isNotEmpty) ...[
            const SectionHeader('Notes'),
            Text(task.notes, style: context.text.bodyLarge),
          ],
          const SectionHeader('Steps'),
          TopicList(
            topics: task.steps,
            color: tone,
            addHint: 'Add a step',
            onChanged: saveSteps,
          ),
        ],
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.icon, this.title, this.subtitle, {this.tone});

  final IconData icon;
  final String title;
  final String subtitle;
  final Color? tone;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: tone ?? context.colors.primary),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: context.text.titleSmall),
            Text(
              subtitle,
              style: context.text.bodySmall?.copyWith(
                color: tone ?? context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
