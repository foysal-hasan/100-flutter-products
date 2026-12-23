import 'package:keysafe/core/core.dart';

import '../../domain/item.dart';
import '../widgets/vault_widgets.dart';
import 'folders_page.dart';
import 'item_form_page.dart';
import 'settings.dart';

class VaultPage extends StatefulWidget {
  const VaultPage({super.key});

  @override
  State<VaultPage> createState() => _VaultPageState();
}

class _VaultPageState extends State<VaultPage> {
  final _query = TextEditingController();
  ItemKind? _kind;
  String? _folderId;
  bool _favouritesOnly = false;
  ItemSort _sort = ItemSort.title;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _query.clear();
    _kind = null;
    _folderId = null;
    _favouritesOnly = false;
  });

  Future<void> _create() async {
    final kind = await context.sheet<ItemKind>((_) => const _KindPicker());
    if (kind == null || !mounted) return;
    context.push<void>(ItemFormPage(kind: kind, folderId: _folderId));
  }

  @override
  Widget build(BuildContext context) {
    final folders = context.watch<CollectionCubit<Folder>>().items;
    return Scaffold(
      appBar: AppBar(
        title: const Text('KeySafe'),
        actions: [
          IconButton(
            tooltip: _favouritesOnly ? 'Show everything' : 'Show favourites',
            isSelected: _favouritesOnly,
            onPressed: () => setState(() => _favouritesOnly = !_favouritesOnly),
            icon: Icon(
              _favouritesOnly ? Icons.star_rounded : Icons.star_outline_rounded,
            ),
          ),
          PopupMenuButton<ItemSort>(
            tooltip: 'Sort',
            icon: const Icon(Icons.swap_vert_rounded),
            initialValue: _sort,
            onSelected: (sort) => setState(() => _sort = sort),
            itemBuilder: (_) => [
              for (final sort in ItemSort.values)
                PopupMenuItem(value: sort, child: Text(sort.label)),
            ],
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const VaultSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_item',
        onPressed: _create,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add'),
      ),
      body: CollectionView<VaultItem>(
        builder: (context, all) {
          final kept = all.where((i) => !i.isInTrash).toList();
          final items = findItems(
            all,
            query: _query.text,
            kind: _kind,
            folderId: _folderId,
            favouritesOnly: _favouritesOnly,
            sort: _sort,
          );
          return ListView(
            padding: const EdgeInsets.only(bottom: 100),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Column(
                  spacing: 12,
                  children: [
                    const DemoNotice(),
                    SearchField(
                      controller: _query,
                      hint: 'Search the vault',
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
              ChoiceChips<ItemKind?>(
                values: const [null, ...ItemKind.values],
                selected: _kind,
                labelOf: (k) => k?.label ?? 'All',
                onSelected: (k) => setState(() => _kind = k),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              const SizedBox(height: 14),
              _FolderStrip(
                folders: folders,
                items: kept,
                selected: _folderId,
                onSelected: (id) =>
                    setState(() => _folderId = id == _folderId ? null : id),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: items.isNotEmpty
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: [
                          Text(
                            '${items.length} '
                            '${items.length == 1 ? 'item' : 'items'}',
                            style: context.text.labelLarge?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                          ItemList(items),
                        ],
                      )
                    : kept.isEmpty
                    ? EmptyState(
                        icon: Icons.shield_outlined,
                        title: 'The vault is empty',
                        message: 'Add a sample login, card or note.',
                        actionLabel: 'Add item',
                        onAction: _create,
                      )
                    : EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'Nothing found',
                        actionLabel: 'Clear filters',
                        onAction: _clear,
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FolderStrip extends StatelessWidget {
  const _FolderStrip({
    required this.folders,
    required this.items,
    required this.selected,
    required this.onSelected,
  });

  final List<Folder> folders;
  final List<VaultItem> items;
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 84,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        for (final folder in folders)
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: _FolderCard(
              icon: Icons.folder_rounded,
              color: folderColors[folder.color],
              title: folder.name,
              detail: '${items.where((i) => i.folderId == folder.id).length}',
              isSelected: folder.id == selected,
              onTap: () => onSelected(folder.id),
            ),
          ),
        _FolderCard(
          icon: Icons.create_new_folder_outlined,
          color: context.colors.primary,
          title: 'Manage',
          detail: '',
          isSelected: false,
          onTap: () => context.push<void>(const FoldersPage()),
        ),
      ],
    ),
  );
}

class _FolderCard extends StatelessWidget {
  const _FolderCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.detail,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String detail;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 112,
    child: AppCard(
      color: isSelected ? color : null,
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                icon,
                color: isSelected ? Colors.white : toneOf(context, color),
              ),
              Text(
                detail,
                style: context.text.titleMedium?.copyWith(
                  color: isSelected ? Colors.white : null,
                ),
              ),
            ],
          ),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleSmall?.copyWith(
              color: isSelected ? Colors.white : null,
            ),
          ),
        ],
      ),
    ),
  );
}

class _KindPicker extends StatelessWidget {
  const _KindPicker();

  static String _hint(ItemKind kind) => switch (kind) {
    ItemKind.login => 'Username, password and one-time codes',
    ItemKind.card => 'Payment cards with expiry alerts',
    ItemKind.identity => 'Addresses and documents',
    ItemKind.wifi => 'Network name and password',
    ItemKind.note => 'Text you want to keep out of sight',
  };

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('What are you adding?', style: context.text.titleLarge),
      const SizedBox(height: 8),
      for (final kind in ItemKind.values)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: IconBadge(kindIcon(kind), color: kindColor(kind)),
          title: Text(kind.label),
          subtitle: Text(_hint(kind)),
          onTap: () => context.pop(kind),
        ),
    ],
  );
}
