import 'package:mindbranch/core/core.dart';

import '../../domain/map_layout.dart';
import '../../domain/map_tree.dart';
import '../../domain/mind_map.dart';
import '../cubits/history_cubit.dart';
import '../cubits/prefs_cubit.dart';
import '../map_context.dart';
import '../widgets/layout_sheet.dart';
import '../widgets/map_canvas.dart';
import '../widgets/node_toolbar.dart';
import '../widgets/text_prompt.dart';
import 'idea_page.dart';
import 'map_info_page.dart';
import 'outline_page.dart';
import 'present_page.dart';

class EditorPage extends StatefulWidget {
  const EditorPage({super.key, required this.mapId, this.initialNodeId});

  final String mapId;
  final String? initialNodeId;

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  final _view = MapViewController();
  late String? _selected = widget.initialNodeId;
  bool _connecting = false;

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  void _tapNode(MindMap map, MindNode node) {
    final source = _selected;
    if (_connecting && source != null && source != node.id) {
      context.history.commit(map.toggleLink(source, node.id));
      setState(() => _connecting = false);
      return;
    }
    setState(() {
      _connecting = false;
      _selected = _selected == node.id ? null : node.id;
    });
  }

  Future<void> _addNode(MindMap map) async {
    final text = await promptText(
      context,
      title: 'New idea',
      action: 'Add idea',
    );
    if (text == null || !mounted) return;
    final root = map.nodes.first;
    final parent = map.node(_selected) ?? root;
    final siblings = MapTree(map).childrenOf(parent.id).length;
    final node = placeUnder(
      map,
      parent.id,
      MindNode(
        id: newId(),
        text: text,
        x: 0,
        y: 0,
        color: parent.id == root.id
            ? nodePalette[1 + siblings % (nodePalette.length - 1)]
            : parent.color,
      ),
    );
    context.history.commit(
      map
          .replaceNode(parent.copyWith(collapsed: false))
          .addNode(node, parentId: parent.id),
      tidy: context.read<PrefsCubit>().state.autoTidy,
    );
    setState(() => _selected = node.id);
  }

  void _deleteNode(MindMap map, MindNode node) {
    final count = MapTree(map).descendants(node.id).length;
    final history = context.history..commit(map.removeBranch(node.id));
    setState(() => _selected = null);
    context.undoable(
      count == 0
          ? '${node.text} deleted'
          : '${node.text} and ${countLabel(count, 'branch', 'branches')} deleted',
      () => history.undo(map.id),
    );
  }

  Future<void> _arrange(MindMap map) async {
    final layout = await showLayoutSheet(context, map.layout);
    if (layout == null || !mounted) return;
    context.history.commit(map.copyWith(layout: layout), tidy: true);
    final arranged = context.mapsCubit.byId(map.id);
    if (arranged != null) _view.fit(arranged);
  }

  @override
  Widget build(BuildContext context) {
    final map = context.watchMap(widget.mapId);
    if (map == null || map.isDeleted) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.hub_outlined,
          title: 'This map is in the trash',
        ),
      );
    }
    context.watch<HistoryCubit>();
    final history = context.history.of(map.id);
    final selected = map.node(_selected);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Text(
          map.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleLarge?.copyWith(fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: 'Outline',
            onPressed: () => context.push<void>(OutlinePage(mapId: map.id)),
            icon: const Icon(Icons.format_list_bulleted_rounded),
          ),
          IconButton(
            tooltip: 'Present',
            onPressed: () => context.push<void>(PresentPage(mapId: map.id)),
            icon: const Icon(Icons.play_circle_outline_rounded),
          ),
          IconButton(
            tooltip: 'Map details',
            onPressed: () => context.push<void>(MapInfoPage(mapId: map.id)),
            icon: const Icon(Icons.info_outline_rounded),
          ),
        ],
      ),
      floatingActionButton: selected == null
          ? FloatingActionButton(
              tooltip: 'Add idea',
              onPressed: () => _addNode(map),
              child: const Icon(Icons.add_rounded),
            )
          : null,
      bottomNavigationBar: selected == null
          ? null
          : NodeToolbar(
              node: selected,
              isRoot: selected.id == map.nodes.first.id,
              hasBranches: MapTree(map).childrenOf(selected.id).isNotEmpty,
              connecting: _connecting,
              onAdd: () => _addNode(map),
              onDetails: () => context.push<void>(
                IdeaPage(mapId: map.id, nodeId: selected.id),
              ),
              onConnect: () => setState(() => _connecting = !_connecting),
              onCollapse: () => context.history.commit(
                map.replaceNode(
                  selected.copyWith(collapsed: !selected.collapsed),
                ),
              ),
              onTask: () => context.history.commit(
                map.replaceNode(
                  selected.copyWith(
                    status: selected.isTask ? TaskStatus.none : TaskStatus.open,
                    due: () => null,
                  ),
                ),
              ),
              onDelete: () => _deleteNode(map, selected),
              onColor: (c) => context.history.commit(
                map.replaceNode(selected.copyWith(color: c)),
              ),
            ),
      body: Stack(
        children: [
          Positioned.fill(
            child: MapCanvas(
              map: map,
              view: _view,
              showGrid: context.watch<PrefsCubit>().state.showGrid,
              selectedId: _selected,
              focusId: widget.initialNodeId,
              onTapNode: (node) => _tapNode(map, node),
              onOpenNode: (node) =>
                  context.push<void>(IdeaPage(mapId: map.id, nodeId: node.id)),
              onMoved: (node) => context.history.commit(map.replaceNode(node)),
              onTapEmpty: () => setState(() {
                _selected = null;
                _connecting = false;
              }),
            ),
          ),
          Positioned(
            left: 12,
            bottom: 16,
            child: _CanvasControls(
              onUndo: history.canUndo
                  ? () => context.history.undo(map.id)
                  : null,
              onRedo: history.canRedo
                  ? () => context.history.redo(map.id)
                  : null,
              onFit: () => _view.fit(map),
              onArrange: () => _arrange(map),
            ),
          ),
        ],
      ),
    );
  }
}

class _CanvasControls extends StatelessWidget {
  const _CanvasControls({
    required this.onUndo,
    required this.onRedo,
    required this.onFit,
    required this.onArrange,
  });

  final VoidCallback? onUndo;
  final VoidCallback? onRedo;
  final VoidCallback onFit;
  final VoidCallback onArrange;

  @override
  Widget build(BuildContext context) => Card(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (tooltip, icon, action) in [
          ('Undo', Icons.undo_rounded, onUndo),
          ('Redo', Icons.redo_rounded, onRedo),
          ('Fit map', Icons.fit_screen_rounded, onFit),
          ('Arrange', Icons.auto_fix_high_rounded, onArrange),
        ])
          IconButton(tooltip: tooltip, onPressed: action, icon: Icon(icon)),
      ],
    ),
  );
}
