import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../../domain/folder.dart';
import '../widgets/common.dart';
import '../widgets/document_list.dart';
import '../widgets/folder_card.dart';
import '../widgets/folder_picker.dart';
import '../widgets/folder_sheet.dart';
import '../widgets/scan_button.dart';

class FolderPage extends StatefulWidget {
  const FolderPage({super.key, required this.folderId});

  final String folderId;

  @override
  State<FolderPage> createState() => _FolderPageState();
}

class _FolderPageState extends State<FolderPage> {
  final _selected = <String>{};

  void _toggle(ScanDocument document) => setState(
    () => _selected.contains(document.id)
        ? _selected.remove(document.id)
        : _selected.add(document.id),
  );

  Future<void> _moveSelected(List<ScanDocument> documents) async {
    final cubit = context.documents;
    final target = await pickFolder(context, current: widget.folderId);
    if (target == null || !mounted) return;
    for (final document in documents) {
      cubit.update(document.copyWith(folderId: target.id));
    }
    setState(_selected.clear);
    context.undoable('${documents.length} moved to ${target.name}', () {
      for (final document in documents) {
        cubit.update(document);
      }
    });
  }

  void _mergeSelected(List<ScanDocument> documents) {
    final cubit = context.documents;
    final first = documents.first;
    final others = documents.skip(1).toList();
    final now = DateTime.now();
    cubit.update(mergeDocuments(first, others));
    for (final other in others) {
      cubit.update(other.copyWith(deletedAt: () => now));
    }
    setState(_selected.clear);
    context.undoable('Merged into ${first.title}', () {
      documents.forEach(cubit.update);
    });
  }

  void _binSelected(List<ScanDocument> documents) {
    context.binWithUndo(documents);
    setState(_selected.clear);
  }

  Future<void> _moveFolder(Folder folder, FolderTree tree) async {
    final cubit = context.read<CollectionCubit<Folder>>();
    final target = await pickFolder(
      context,
      current: folder.parentId,
      isAllowed: (candidate) => tree.canMove(folder.id, candidate.id),
    );
    if (target != null) {
      cubit.update(folder.copyWith(parentId: () => target.id));
    }
  }

  Future<void> _deleteFolder(Folder folder, FolderTree tree) async {
    final hasContent =
        tree.childrenOf(folder.id).isNotEmpty ||
        context.documents.items.any((d) => d.folderId == folder.id);
    if (hasContent) {
      context.toast('Move or bin its contents first');
      return;
    }
    final cubit = context.read<CollectionCubit<Folder>>()..remove(folder.id);
    context
      ..undoable('${folder.name} deleted', () => cubit.add(folder))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final tree = FolderTree(context.watch<CollectionCubit<Folder>>().items);
    final folder = tree[widget.folderId];
    if (folder == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.folder_off_outlined,
          title: 'This folder was deleted',
        ),
      );
    }
    final documents =
        context
            .watch<CollectionCubit<ScanDocument>>()
            .items
            .where((d) => d.isVisible && d.folderId == folder.id)
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final selected = documents.where((d) => _selected.contains(d.id)).toList();
    final children = tree.childrenOf(folder.id);
    final path = tree.pathOf(folder.id);
    return PopScope(
      canPop: selected.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(_selected.clear);
      },
      child: Scaffold(
        appBar: selected.isEmpty
            ? AppBar(title: Text(folder.name), actions: [_menu(folder, tree)])
            : AppBar(
                leading: IconButton(
                  tooltip: 'Clear selection',
                  onPressed: () => setState(_selected.clear),
                  icon: const Icon(Icons.close_rounded),
                ),
                title: Text('${selected.length} selected'),
                actions: [
                  IconButton(
                    tooltip: 'Merge into one',
                    onPressed: selected.length < 2
                        ? null
                        : () => _mergeSelected(selected),
                    icon: const Icon(Icons.merge_rounded),
                  ),
                  IconButton(
                    tooltip: 'Move selected',
                    onPressed: () => _moveSelected(selected),
                    icon: const Icon(Icons.drive_file_move_outlined),
                  ),
                  IconButton(
                    tooltip: 'Bin selected',
                    onPressed: () => _binSelected(selected),
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                ],
              ),
        floatingActionButton: ScanButton(
          heroTag: 'folder_scan_${folder.id}',
          folderId: folder.id,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            if (path.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  path.map((f) => f.name).join(' / '),
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            if (children.isNotEmpty) ...[
              FolderGrid(folders: children),
              const SizedBox(height: 20),
            ],
            if (documents.isEmpty && children.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 60),
                child: EmptyState(
                  icon: Icons.folder_open_rounded,
                  title: 'This folder is empty',
                  message: 'Scan a page or move documents here.',
                ),
              )
            else if (documents.isNotEmpty) ...[
              DocumentList(
                documents: documents,
                selected: _selected,
                onToggle: _toggle,
              ),
              const SizedBox(height: 18),
              Text(
                'Press and hold to select several.',
                textAlign: TextAlign.center,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _menu(Folder folder, FolderTree tree) => PopupMenuButton<VoidCallback>(
    tooltip: 'Folder options',
    onSelected: (action) => action(),
    itemBuilder: (_) => [
      PopupMenuItem(
        value: () =>
            context.sheet<void>((_) => FolderSheet(parentId: folder.id)),
        child: const Text('New folder inside'),
      ),
      PopupMenuItem(
        value: () => context.sheet<void>((_) => FolderSheet(folder: folder)),
        child: const Text('Rename or recolour'),
      ),
      PopupMenuItem(
        value: () => _moveFolder(folder, tree),
        child: const Text('Move folder'),
      ),
      if (folder.parentId != null)
        PopupMenuItem(
          value: () => context.read<CollectionCubit<Folder>>().update(
            folder.copyWith(parentId: () => null),
          ),
          child: const Text('Move to top level'),
        ),
      PopupMenuItem(
        value: () => _deleteFolder(folder, tree),
        child: const Text('Delete folder'),
      ),
    ],
  );
}
