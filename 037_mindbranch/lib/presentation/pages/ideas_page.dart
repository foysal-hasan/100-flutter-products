import 'package:mindbranch/core/core.dart';

import '../../domain/map_tree.dart';
import '../../domain/mind_map.dart';
import '../map_context.dart';
import 'editor_page.dart';

/// Finds ideas by text or note across every map, filtered by marker.
class IdeasPage extends StatefulWidget {
  const IdeasPage({super.key});

  @override
  State<IdeasPage> createState() => _IdeasPageState();
}

class _IdeasPageState extends State<IdeasPage> {
  final _search = TextEditingController();
  String _query = '';
  Marker _marker = Marker.none;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    setState(() {
      _query = '';
      _marker = Marker.none;
    });
  }

  bool _matches(MindNode n) =>
      '${n.text} ${n.notes}'.toLowerCase().contains(_query) &&
      (_marker == Marker.none || n.marker == _marker);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Find an idea')),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
          child: SearchField(
            controller: _search,
            hint: 'Search ideas and notes',
            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
          ),
        ),
        ChoiceChips<Marker>(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          values: Marker.values,
          selected: _marker,
          labelOf: (m) => m == Marker.none ? 'Any' : m.label,
          onSelected: (m) => setState(() => _marker = m),
        ),
        Expanded(
          child: CollectionView<MindMap>(
            builder: (context, maps) {
              final groups = {
                for (final map in maps)
                  if (!map.isDeleted) map: map.nodes.where(_matches).toList(),
              }..removeWhere((_, nodes) => nodes.isEmpty);
              if (groups.isEmpty) {
                return EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No matching ideas',
                  actionLabel: 'Clear filters',
                  onAction: _clear,
                );
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                children: [
                  for (final MapEntry(key: map, value: nodes) in groups.entries)
                    _MapHits(map: map, nodes: nodes),
                ],
              );
            },
          ),
        ),
      ],
    ),
  );
}

class _MapHits extends StatelessWidget {
  const _MapHits({required this.map, required this.nodes});

  final MindMap map;
  final List<MindNode> nodes;

  @override
  Widget build(BuildContext context) {
    final tree = MapTree(map);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 8),
          child: Text(map.title, style: context.text.titleMedium),
        ),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (i, node) in nodes.indexed) ...[
                if (i > 0) const Divider(indent: 52),
                ListTile(
                  leading: Icon(
                    markerIcons[node.marker] ?? Icons.circle,
                    size: node.marker == Marker.none ? 13 : 20,
                    color: Color(node.color),
                  ),
                  title: Text(node.text),
                  subtitle: Text(
                    node.notes.isNotEmpty
                        ? node.notes
                        : switch (tree.parent[node.id]) {
                            final id? => 'Under ${map.node(id)!.text}',
                            _ => 'Central idea',
                          },
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  onTap: () => context.push<void>(
                    EditorPage(mapId: map.id, initialNodeId: node.id),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
