import 'package:mindbranch/core/core.dart';

import '../../domain/mind_map.dart';
import '../map_context.dart';

/// Turns an idea into a task with an optional due date.
class IdeaTaskCard extends StatelessWidget {
  const IdeaTaskCard({super.key, required this.node, required this.onChanged});

  final MindNode node;
  final ValueChanged<MindNode> onChanged;

  Future<void> _pickDue(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: node.due ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date != null) onChanged(node.copyWith(due: () => date));
  }

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        SwitchListTile(
          title: const Text('This is a task'),
          subtitle: const Text('Shown in the Tasks tab'),
          value: node.isTask,
          onChanged: (on) => onChanged(
            node.copyWith(
              status: on ? TaskStatus.open : TaskStatus.none,
              due: () => null,
            ),
          ),
        ),
        if (node.isTask) ...[
          const Divider(),
          CheckboxListTile(
            title: const Text('Done'),
            value: node.isDone,
            onChanged: (done) => onChanged(
              node.copyWith(
                status: done ?? false ? TaskStatus.done : TaskStatus.open,
              ),
            ),
          ),
          ListTile(
            title: const Text('Due'),
            subtitle: Text(node.due == null ? 'No date' : dueLabel(node.due!)),
            trailing: node.due == null
                ? const Icon(Icons.event_rounded)
                : IconButton(
                    tooltip: 'Clear date',
                    onPressed: () => onChanged(node.copyWith(due: () => null)),
                    icon: const Icon(Icons.close_rounded),
                  ),
            onTap: () => _pickDue(context),
          ),
        ],
      ],
    ),
  );
}
