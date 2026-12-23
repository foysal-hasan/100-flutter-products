import 'package:mindbranch/core/core.dart';

import '../../domain/library.dart';
import '../../domain/mind_map.dart';
import '../map_context.dart';
import '../widgets/folder_sheet.dart';

class FoldersPage extends StatelessWidget {
  const FoldersPage({super.key});

  /// Maps of a deleted folder stay in the library without a folder.
  Future<void> _delete(
    BuildContext context,
    MapFolder folder,
    List<MindMap> maps,
  ) async {
    final folders = context.read<CollectionCubit<MapFolder>>();
    final cubit = context.mapsCubit;
    context.undoable('${folder.name} deleted', () async {
      await folders.add(folder);
      for (final map in maps) {
        await cubit.update(map);
      }
    });
    await folders.remove(folder.id);
    for (final map in maps) {
      await cubit.update(map.copyWith(folderId: ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final maps = context.watchMaps();
    return Scaffold(
      appBar: AppBar(title: const Text('Folders')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new_folder',
        onPressed: () => context.sheet<void>((_) => const FolderForm()),
        icon: const Icon(Icons.create_new_folder_outlined),
        label: const Text('New folder'),
      ),
      body: CollectionView<MapFolder>(
        empty: const EmptyState(
          icon: Icons.folder_open_rounded,
          title: 'No folders',
          message: 'Group maps by project or area of life.',
        ),
        builder: (context, folders) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          itemCount: folders.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final folder = folders[i];
            final inside = maps.where((m) => m.folderId == folder.id).toList();
            final live = inside.where((m) => !m.isDeleted).length;
            return AppCard(
              padding: const EdgeInsets.fromLTRB(16, 8, 6, 8),
              onTap: () =>
                  context.sheet<void>((_) => FolderForm(folder: folder)),
              child: Row(
                children: [
                  Icon(
                    Icons.folder_rounded,
                    size: 32,
                    color: Color(folder.color),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(folder.name, style: context.text.titleMedium),
                        Text(
                          countLabel(live, 'map'),
                          style: context.text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Delete ${folder.name}',
                    onPressed: () => _delete(context, folder, inside),
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
