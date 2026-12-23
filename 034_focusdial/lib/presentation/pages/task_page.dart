import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import '../cubits/timer_cubit.dart';
import '../widgets/block_form.dart';
import '../widgets/session_tile.dart';
import '../widgets/visuals.dart';
import 'focus_mode_page.dart';
import 'project_page.dart';
import 'task_form_page.dart';

class TaskPage extends StatelessWidget {
  const TaskPage({super.key, required this.taskId});

  final String taskId;

  void _delete(BuildContext context, FocusTask task) {
    final cubit = context.read<CollectionCubit<FocusTask>>()..remove(task.id);
    final timer = context.read<TimerCubit>();
    if (timer.state.taskId == task.id) timer.linkTask(null);
    context
      ..undoToast('Task deleted', () => cubit.add(task))
      ..pop<void>();
  }

  void _focus(BuildContext context, FocusTask task) {
    final timer = context.read<TimerCubit>()..linkTask(task.id);
    if (!timer.state.running) timer.start();
    context.push<void>(const FocusModePage());
  }

  @override
  Widget build(BuildContext context) {
    final task = context.watch<CollectionCubit<FocusTask>>().byId(taskId);
    if (task == null) return const Scaffold();
    final project = context.projectOf(taskId);
    final color = Color(project?.color ?? 0xFF94A3B8);
    final sessions =
        context
            .watch<CollectionCubit<FocusSession>>()
            .state
            .items
            .where((s) => s.taskId == taskId)
            .toList()
          ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    final rounds = sessions.where((s) => s.completed).length;
    final minutes = sessions.fold<int>(0, (sum, s) => sum + s.minutes);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit task',
            onPressed: () => context.push<void>(TaskFormPage(task: task)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete task',
            onPressed: () => _delete(context, task),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(Gap.lg),
        child: task.done
            ? OutlinedButton(
                onPressed: () => context
                    .read<CollectionCubit<FocusTask>>()
                    .update(task.copyWith(done: false)),
                child: const Text('Reopen task'),
              )
            : Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.sheet<void>(
                        (_) => BlockForm(day: DateTime.now(), taskId: task.id),
                      ),
                      child: const Text('Book time'),
                    ),
                  ),
                  const SizedBox(width: Gap.md),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _focus(context, task),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Focus'),
                    ),
                  ),
                ],
              ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          if (project != null)
            Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                onTap: () =>
                    context.push<void>(ProjectPage(projectId: project.id)),
                child: Text(
                  project.name,
                  style: context.text.labelLarge?.copyWith(
                    color: context.readable(color),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 4),
          Text(task.title, style: context.text.headlineMedium),
          if (task.notes.isNotEmpty) ...[
            const SizedBox(height: Gap.sm),
            Text(
              task.notes,
              style: context.text.bodyLarge?.copyWith(color: context.muted),
            ),
          ],
          const SizedBox(height: Gap.xl),
          _RoundTally(done: rounds, planned: task.estimate, color: color),
          const SizedBox(height: Gap.md),
          Text(
            rounds > task.estimate
                ? '${formatMinutes(minutes)} spent, ${rounds - task.estimate} more than planned'
                : '${formatMinutes(minutes)} spent, ${task.estimate - rounds} of ${task.estimate} rounds left',
            style: context.text.bodyMedium?.copyWith(color: context.muted),
          ),
          SectionHeader('Sessions (${sessions.length})'),
          if (sessions.isEmpty)
            const AppCard(child: Text('Your focus rounds will appear here.')),
          for (final session in sessions.take(30))
            SessionTile(session: session, showTask: false),
        ],
      ),
    );
  }
}

/// One block per planned round; rounds beyond the plan are outlined.
class _RoundTally extends StatelessWidget {
  const _RoundTally({
    required this.done,
    required this.planned,
    required this.color,
  });

  final int done;
  final int planned;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final total = done > planned ? done : planned;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (var i = 0; i < total; i++)
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: i < done && i < planned
                  ? color
                  : i < done
                  ? color.withValues(alpha: 0.25)
                  : context.colors.outlineVariant,
              borderRadius: BorderRadius.circular(6),
              border: i >= planned ? Border.all(color: color, width: 2) : null,
            ),
          ),
      ],
    );
  }
}
