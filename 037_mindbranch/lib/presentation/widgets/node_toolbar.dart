import 'package:mindbranch/core/core.dart';

import '../../domain/mind_map.dart';

/// Actions for the selected idea.
class NodeToolbar extends StatelessWidget {
  const NodeToolbar({
    super.key,
    required this.node,
    required this.isRoot,
    required this.hasBranches,
    required this.connecting,
    required this.onAdd,
    required this.onDetails,
    required this.onConnect,
    required this.onCollapse,
    required this.onTask,
    required this.onDelete,
    required this.onColor,
  });

  final MindNode node;
  final bool isRoot;
  final bool hasBranches;
  final bool connecting;
  final VoidCallback onAdd;
  final VoidCallback onDetails;
  final VoidCallback onConnect;
  final VoidCallback onCollapse;
  final VoidCallback onTask;
  final VoidCallback onDelete;
  final ValueChanged<int> onColor;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surfaceContainerLow,
    child: DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.colors.outlineVariant)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (connecting)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Tap another idea to connect or disconnect',
                    style: context.text.labelLarge?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final (i, c) in nodePalette.indexed)
                      IconButton(
                        tooltip: 'Colour ${i + 1}',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => onColor(c),
                        icon: Icon(
                          c == node.color
                              ? Icons.check_circle_rounded
                              : Icons.circle,
                          color: Color(c),
                        ),
                      ),
                  ],
                ),
              Row(
                children: [
                  _Action(
                    tooltip: 'Add branch',
                    label: 'Branch',
                    icon: Icons.add_circle_rounded,
                    onTap: onAdd,
                  ),
                  _Action(
                    tooltip: 'Idea details',
                    label: 'Details',
                    icon: Icons.edit_note_rounded,
                    onTap: onDetails,
                  ),
                  _Action(
                    tooltip: node.isTask ? 'Remove task' : 'Make a task',
                    label: 'Task',
                    icon: node.isTask
                        ? Icons.check_box_rounded
                        : Icons.check_box_outline_blank_rounded,
                    onTap: onTask,
                  ),
                  _Action(
                    tooltip: 'Connect',
                    label: 'Connect',
                    icon: Icons.link_rounded,
                    active: connecting,
                    onTap: onConnect,
                  ),
                  if (hasBranches)
                    _Action(
                      tooltip: node.collapsed
                          ? 'Show branches'
                          : 'Hide branches',
                      label: node.collapsed ? 'Expand' : 'Fold',
                      icon: node.collapsed
                          ? Icons.unfold_more_rounded
                          : Icons.unfold_less_rounded,
                      onTap: onCollapse,
                    ),
                  if (!isRoot)
                    _Action(
                      tooltip: 'Delete idea',
                      label: 'Delete',
                      icon: Icons.delete_outline_rounded,
                      onTap: onDelete,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Action extends StatelessWidget {
  const _Action({
    required this.tooltip,
    required this.label,
    required this.icon,
    required this.onTap,
    this.active = false,
  });

  final String tooltip;
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? context.colors.primary : context.colors.onSurface;
    return Expanded(
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                Icon(icon, color: color),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.labelSmall?.copyWith(
                    color: color,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
