import 'package:mindbranch/core/core.dart';

import '../../domain/library.dart';
import '../../domain/mind_map.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/create_sheet.dart';
import '../widgets/map_card.dart';
import 'folders_page.dart';
import 'mindbranch_settings_page.dart';
import 'trash_page.dart';

class MapsPage extends StatefulWidget {
  const MapsPage({super.key});

  @override
  State<MapsPage> createState() => _MapsPageState();
}

class _MapsPageState extends State<MapsPage> {
  /// Null shows every folder.
  String? _folderId;
  String _query = '';
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    setState(() {
      _query = '';
      _folderId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final folders = context.watch<CollectionCubit<MapFolder>>().state.items;
    final sort = context.watch<PrefsCubit>().state.sort;
    final folderId = folders.any((f) => f.id == _folderId) ? _folderId : null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your maps'),
        actions: [
          PopupMenuButton<MapSort>(
            tooltip: 'Sort maps',
            icon: const Icon(Icons.sort_rounded),
            initialValue: sort,
            onSelected: context.read<PrefsCubit>().setSort,
            itemBuilder: (_) => [
              for (final s in MapSort.values)
                PopupMenuItem(value: s, child: Text(s.label)),
            ],
          ),
          PopupMenuButton<Widget>(
            tooltip: 'Library',
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (page) => context.push<void>(page),
            itemBuilder: (_) => const [
              PopupMenuItem(value: FoldersPage(), child: Text('Folders')),
              PopupMenuItem(value: TrashPage(), child: Text('Trash')),
              PopupMenuItem(
                value: MindBranchSettingsPage(),
                child: Text('Settings'),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new_map',
        onPressed: () => showCreateSheet(context, folderId: folderId ?? ''),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New map'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: SearchField(
              controller: _search,
              hint: 'Search maps',
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: ChoiceChips<String?>(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              values: [null, for (final f in folders) f.id],
              selected: folderId,
              labelOf: (id) => id == null
                  ? 'All'
                  : folders.firstWhere((f) => f.id == id).name,
              onSelected: (id) => setState(() => _folderId = id),
            ),
          ),
          Expanded(
            child: CollectionView<MindMap>(
              builder: (context, all) {
                final maps = browseMaps(
                  all,
                  folderId: folderId,
                  query: _query,
                  sort: sort,
                );
                if (maps.isEmpty) {
                  final filtered = folderId != null || _query.isNotEmpty;
                  return EmptyState(
                    icon: Icons.hub_outlined,
                    title: filtered ? 'No maps here' : 'No maps yet',
                    message: filtered
                        ? 'Nothing matches this folder and search.'
                        : 'Start with one central idea and branch out.',
                    actionLabel: filtered ? 'Show all maps' : null,
                    onAction: _clear,
                  );
                }
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 240,
                    mainAxisExtent: 226,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                  ),
                  itemCount: maps.length,
                  itemBuilder: (context, i) => MapCard(map: maps[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
