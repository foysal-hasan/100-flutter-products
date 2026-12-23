import 'package:mindbranch/core/core.dart';

import '../../domain/library.dart';
import '../../domain/mind_map.dart';
import '../map_context.dart';
import 'idea_page.dart';

/// Open tasks from every map, grouped by urgency.
class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  /// Tasks due today or earlier, for the tab badge.
  static int urgentCount(BuildContext context) {
    final groups = groupTasks(context.watchMaps(), DateTime.now());
    return groups[TaskBucket.overdue]!.length +
        groups[TaskBucket.today]!.length;
  }

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  bool _showDone = false;
  String? _mapId;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Tasks'),
      actions: [
        IconButton(
          tooltip: _showDone ? 'Hide done tasks' : 'Show done tasks',
          onPressed: () => setState(() => _showDone = !_showDone),
          icon: Icon(
            _showDone
                ? Icons.check_circle_rounded
                : Icons.check_circle_outline_rounded,
          ),
        ),
      ],
    ),
    body: CollectionView<MindMap>(
      builder: (context, maps) {
        final withTasks = maps
            .where((m) => !m.isDeleted && m.nodes.any((n) => n.isTask))
            .toList();
        final mapId = withTasks.any((m) => m.id == _mapId) ? _mapId : null;
        final groups = groupTasks([
          for (final m in withTasks)
            if (mapId == null || m.id == mapId) m,
        ], DateTime.now());
        final shown = [
          for (final bucket in TaskBucket.values)
            if (groups[bucket]!.isNotEmpty &&
                (bucket != TaskBucket.done || _showDone))
              bucket,
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ChoiceChips<String?>(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              values: [null, for (final m in withTasks) m.id],
              selected: mapId,
              labelOf: (id) => id == null
                  ? 'All maps'
                  : withTasks.firstWhere((m) => m.id == id).title,
              onSelected: (id) => setState(() => _mapId = id),
            ),
            Expanded(
              child: shown.isEmpty
                  ? EmptyState(
                      icon: Icons.task_alt_rounded,
                      title: 'Nothing left to do',
                      message:
                          'Turn any idea into a task and it shows up here.',
                      actionLabel: mapId == null ? null : 'Show all maps',
                      onAction: () => setState(() => _mapId = null),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                      children: [
                        for (final bucket in shown) ...[
                          Padding(
                            padding: const EdgeInsets.only(top: 18, bottom: 8),
                            child: Text(
                              '${bucket.label}  ${groups[bucket]!.length}',
                              style: context.text.titleMedium?.copyWith(
                                color: bucket == TaskBucket.overdue
                                    ? context.colors.error
                                    : null,
                              ),
                            ),
                          ),
                          AppCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                for (final (i, task)
                                    in groups[bucket]!.indexed) ...[
                                  if (i > 0) const Divider(indent: 56),
                                  _TaskTile(task: task, bucket: bucket),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        );
      },
    ),
  );
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.task, required this.bucket});

  final MapTask task;
  final TaskBucket bucket;

  void _toggle(BuildContext context) {
    final history = context.history;
    context.toggleTask(task.map, task.node);
    if (!task.node.isDone) {
      context.undoable(
        '${task.node.text} done',
        () => history.undo(task.map.id),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final node = task.node;
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 6, right: 14),
      leading: Checkbox(
        value: node.isDone,
        shape: const CircleBorder(),
        activeColor: Color(node.color),
        onChanged: (_) => _toggle(context),
      ),
      title: Text(
        node.text,
        style: context.text.titleSmall?.copyWith(
          fontSize: 15,
          decoration: node.isDone ? TextDecoration.lineThrough : null,
        ),
      ),
      subtitle: Text(
        task.map.title,
        style: context.text.bodySmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      trailing: node.due == null || node.isDone
          ? null
          : Pill(
              dueLabel(node.due!),
              color: bucket == TaskBucket.overdue
                  ? context.colors.error
                  : Color(node.color),
            ),
      onTap: () =>
          context.push<void>(IdeaPage(mapId: task.map.id, nodeId: node.id)),
    );
  }
}
