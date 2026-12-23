import 'package:mindbranch/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/map_tree.dart';
import '../../domain/mind_map.dart';
import '../../domain/outline.dart';
import '../cubits/history_cubit.dart';
import '../map_context.dart';
import '../widgets/text_prompt.dart';
import 'idea_page.dart';

/// The map as an indented list. Structure edits rearrange the canvas.
class OutlinePage extends StatefulWidget {
  const OutlinePage({super.key, required this.mapId});

  final String mapId;

  @override
  State<OutlinePage> createState() => _OutlinePageState();
}

class _OutlinePageState extends State<OutlinePage> {
  String? _selected;

  void _restructure(MindMap next) => context.history.commit(next, tidy: true);

  Future<void> _addBelow(MindMap map, MindNode node) async {
    final text = await promptText(
      context,
      title: 'Add under ${node.text}',
      action: 'Add idea',
    );
    if (text == null || !mounted) return;
    final isRoot = node.id == map.nodes.first.id;
    final siblings = MapTree(map).childrenOf(node.id).length;
    _restructure(
      map
          .replaceNode(node.copyWith(collapsed: false))
          .addNode(
            MindNode(
              id: newId(),
              text: text,
              x: 0,
              y: 0,
              color: isRoot
                  ? nodePalette[1 + siblings % (nodePalette.length - 1)]
                  : node.color,
            ),
            parentId: node.id,
          ),
    );
  }

  Future<void> _copy(MindMap map) async {
    await Clipboard.setData(ClipboardData(text: toOutline(map)));
    if (mounted) context.toast('Outline copied as text');
  }

  @override
  Widget build(BuildContext context) {
    final map = context.watchMap(widget.mapId);
    if (map == null) return Scaffold(appBar: AppBar());
    context.watch<HistoryCubit>();
    final history = context.history.of(map.id);
    final tree = MapTree(map);
    final rows = tree.flatten(visibleOnly: true);
    final selected = map.node(_selected);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Outline'),
        actions: [
          IconButton(
            tooltip: 'Undo',
            onPressed: history.canUndo
                ? () => context.history.undo(map.id)
                : null,
            icon: const Icon(Icons.undo_rounded),
          ),
          IconButton(
            tooltip: 'Copy as text',
            onPressed: () => _copy(map),
            icon: const Icon(Icons.copy_rounded),
          ),
        ],
      ),
      bottomNavigationBar: selected == null
          ? null
          : _OutlineToolbar(
              isRoot: tree.roots.contains(selected.id),
              onAdd: () => _addBelow(map, selected),
              onOutdent: () => _restructure(map.outdent(selected.id)),
              onIndent: () => _restructure(map.indent(selected.id)),
              onUp: () => _restructure(map.reorder(selected.id, -1)),
              onDown: () => _restructure(map.reorder(selected.id, 1)),
              onDetails: () => context.push<void>(
                IdeaPage(mapId: map.id, nodeId: selected.id),
              ),
            ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 24),
        itemCount: rows.length,
        itemBuilder: (context, i) => _OutlineRow(
          node: rows[i],
          depth: tree.depth[rows[i].id]!,
          hasBranches: tree.childrenOf(rows[i].id).isNotEmpty,
          selected: rows[i].id == _selected,
          onTap: () => setState(
            () => _selected = _selected == rows[i].id ? null : rows[i].id,
          ),
          onFold: () => context.history.commit(
            map.replaceNode(rows[i].copyWith(collapsed: !rows[i].collapsed)),
          ),
          onCheck: () => context.toggleTask(map, rows[i]),
        ),
      ),
    );
  }
}

class _OutlineRow extends StatelessWidget {
  const _OutlineRow({
    required this.node,
    required this.depth,
    required this.hasBranches,
    required this.selected,
    required this.onTap,
    required this.onFold,
    required this.onCheck,
  });

  final MindNode node;
  final int depth;
  final bool hasBranches;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onFold;
  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) {
    final color = Color(node.color);
    return Material(
      color: selected ? color.withValues(alpha: 0.12) : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.only(left: (depth.clamp(0, 6)) * 20.0, right: 8),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 36,
                child: hasBranches
                    ? IconButton(
                        tooltip: node.collapsed ? 'Expand' : 'Fold',
                        padding: EdgeInsets.zero,
                        onPressed: onFold,
                        icon: Icon(
                          node.collapsed
                              ? Icons.chevron_right_rounded
                              : Icons.expand_more_rounded,
                          color: color,
                        ),
                      )
                    : Icon(Icons.circle, size: 8, color: color),
              ),
              if (node.isTask)
                Checkbox(
                  value: node.isDone,
                  visualDensity: VisualDensity.compact,
                  onChanged: (_) => onCheck(),
                ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        node.text,
                        style:
                            switch (depth) {
                              0 => context.text.titleLarge,
                              1 => context.text.titleMedium,
                              _ => context.text.bodyLarge,
                            }?.copyWith(
                              decoration: node.isDone
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                      ),
                      if (node.notes.isNotEmpty)
                        Text(
                          node.notes,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (node.due != null && !node.isDone)
                Pill(dueLabel(node.due!), color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class _OutlineToolbar extends StatelessWidget {
  const _OutlineToolbar({
    required this.isRoot,
    required this.onAdd,
    required this.onOutdent,
    required this.onIndent,
    required this.onUp,
    required this.onDown,
    required this.onDetails,
  });

  final bool isRoot;
  final VoidCallback onAdd;
  final VoidCallback onOutdent;
  final VoidCallback onIndent;
  final VoidCallback onUp;
  final VoidCallback onDown;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surfaceContainerLow,
    child: SafeArea(
      child: SizedBox(
        height: 58,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final (tooltip, icon, action) in [
              ('Add below', Icons.add_circle_rounded, onAdd),
              (
                'Outdent',
                Icons.format_indent_decrease_rounded,
                isRoot ? null : onOutdent,
              ),
              (
                'Indent',
                Icons.format_indent_increase_rounded,
                isRoot ? null : onIndent,
              ),
              ('Move up', Icons.arrow_upward_rounded, isRoot ? null : onUp),
              (
                'Move down',
                Icons.arrow_downward_rounded,
                isRoot ? null : onDown,
              ),
              ('Idea details', Icons.edit_note_rounded, onDetails),
            ])
              IconButton(tooltip: tooltip, onPressed: action, icon: Icon(icon)),
          ],
        ),
      ),
    ),
  );
}
