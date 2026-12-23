import 'package:mindbranch/core/core.dart';

import '../../domain/map_tree.dart';
import '../../domain/mind_map.dart';
import '../map_context.dart';
import '../widgets/idea_task_card.dart';
import '../widgets/map_picker.dart';
import '../widgets/marker_picker.dart';
import 'editor_page.dart';

/// Everything about one idea: text, notes, task, marker, place in the map and
/// links to other ideas or maps. Text is saved when the page closes.
class IdeaPage extends StatefulWidget {
  const IdeaPage({super.key, required this.mapId, required this.nodeId});

  final String mapId;
  final String nodeId;

  @override
  State<IdeaPage> createState() => _IdeaPageState();
}

class _IdeaPageState extends State<IdeaPage> {
  late final MindNode? _initial = context.mapsCubit
      .byId(widget.mapId)
      ?.node(widget.nodeId);
  late final _text = TextEditingController(text: _initial?.text);
  late final _notes = TextEditingController(text: _initial?.notes);

  @override
  void dispose() {
    _text.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _saveText() {
    final map = context.mapsCubit.byId(widget.mapId);
    final node = map?.node(widget.nodeId);
    if (map == null || node == null) return;
    final text = _text.text.trim();
    context.history.commit(
      map.replaceNode(
        node.copyWith(
          text: text.isEmpty ? node.text : text,
          notes: _notes.text.trim(),
        ),
      ),
    );
  }

  Future<void> _move(MindMap map, MindNode node) async {
    final tree = MapTree(map);
    final targets = tree
        .flatten()
        .where((n) => tree.canMoveUnder(node.id, n.id))
        .toList();
    final target = await context.sheet<String>(
      (context) => _IdeaChoice(title: 'Move under', nodes: targets, tree: tree),
    );
    if (target == null || !mounted) return;
    context.history.commit(map.moveUnder(node.id, target), tidy: true);
  }

  Future<void> _linkMap(MindMap map, MindNode node) async {
    final id = await pickMap(context, exclude: map.id);
    if (id == null || !mounted) return;
    context.history.commit(map.replaceNode(node.copyWith(linkedMapId: id)));
  }

  @override
  Widget build(BuildContext context) {
    final map = context.watchMap(widget.mapId);
    final node = map?.node(widget.nodeId);
    if (map == null || node == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.lightbulb_outline_rounded,
          title: 'This idea was deleted',
        ),
      );
    }
    final tree = MapTree(map);
    final path = tree.pathTo(node.id)..removeLast();
    final linked = context.watchMap(node.linkedMapId);
    final related = [
      for (final l in tree.crossLinks)
        if (l.from == node.id || l.to == node.id)
          map.node(l.from == node.id ? l.to : l.from)!,
    ];
    void commit(MindNode next) => context.history.commit(map.replaceNode(next));
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _saveText();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Idea'),
          actions: [
            IconButton(
              tooltip: 'Show on map',
              onPressed: () {
                _saveText();
                context.push<void>(
                  EditorPage(mapId: map.id, initialNodeId: node.id),
                );
              },
              icon: const Icon(Icons.my_location_rounded),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            Text(
              path.isEmpty
                  ? 'Central idea of ${map.title}'
                  : path.map((n) => n.text).join('  ›  '),
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('idea_text'),
              controller: _text,
              style: context.text.titleLarge,
              maxLength: 80,
              decoration: const InputDecoration(
                hintText: 'Idea',
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('idea_notes'),
              controller: _notes,
              minLines: 3,
              maxLines: 8,
              decoration: const InputDecoration(
                hintText: 'Notes, sources, next thoughts',
              ),
            ),
            const SizedBox(height: 14),
            IdeaTaskCard(node: node, onChanged: commit),
            const SectionHeader('Marker'),
            MarkerPicker(
              selected: node.marker,
              color: Color(node.color),
              onSelected: (m) => commit(node.copyWith(marker: m)),
            ),
            const SectionHeader('Place in the map'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  if (path.isNotEmpty)
                    ListTile(
                      leading: const Icon(
                        Icons.subdirectory_arrow_right_rounded,
                      ),
                      title: Text('Under ${path.last.text}'),
                      trailing: TextButton(
                        onPressed: () => _move(map, node),
                        child: const Text('Move'),
                      ),
                      onTap: () => _open(path.last.id),
                    ),
                  for (final id in tree.childrenOf(node.id))
                    _IdeaTile(
                      node: map.node(id)!,
                      caption: 'Branch',
                      onTap: () => _open(id),
                    ),
                  for (final other in related)
                    _IdeaTile(
                      node: other,
                      caption: 'Connected',
                      onTap: () => _open(other.id),
                    ),
                  if (path.isEmpty && tree.childrenOf(node.id).isEmpty)
                    const ListTile(title: Text('No branches yet')),
                ],
              ),
            ),
            const SectionHeader('Linked map'),
            AppCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: const Icon(Icons.north_east_rounded),
                title: Text(linked?.title ?? 'Link another map'),
                subtitle: Text(
                  linked == null
                      ? 'Jump from this idea to a map of its own'
                      : countLabel(linked.nodes.length, 'idea'),
                ),
                trailing: linked == null
                    ? const Icon(Icons.add_rounded)
                    : IconButton(
                        tooltip: 'Remove link',
                        onPressed: () => commit(node.copyWith(linkedMapId: '')),
                        icon: const Icon(Icons.link_off_rounded),
                      ),
                onTap: linked == null
                    ? () => _linkMap(map, node)
                    : () => context.push<void>(EditorPage(mapId: linked.id)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _open(String nodeId) =>
      context.push<void>(IdeaPage(mapId: widget.mapId, nodeId: nodeId));
}

class _IdeaTile extends StatelessWidget {
  const _IdeaTile({
    required this.node,
    required this.caption,
    required this.onTap,
  });

  final MindNode node;
  final String caption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(Icons.circle, size: 14, color: Color(node.color)),
    title: Text(node.text),
    subtitle: Text(caption),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: onTap,
  );
}

class _IdeaChoice extends StatelessWidget {
  const _IdeaChoice({
    required this.title,
    required this.nodes,
    required this.tree,
  });

  final String title;
  final List<MindNode> nodes;
  final MapTree tree;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: context.text.titleLarge),
      const SizedBox(height: 8),
      if (nodes.isEmpty) const Text('There is nowhere else to move this idea.'),
      for (final n in nodes)
        ListTile(
          contentPadding: EdgeInsets.only(left: tree.depth[n.id]! * 18),
          leading: Icon(Icons.circle, size: 12, color: Color(n.color)),
          title: Text(n.text),
          onTap: () => context.pop(n.id),
        ),
    ],
  );
}
