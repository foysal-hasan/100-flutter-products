import 'package:scanvault/core/core.dart';

import '../../domain/folder.dart';

/// Shows the folder tree and returns the chosen folder. [isAllowed] greys out
/// impossible targets.
Future<Folder?> pickFolder(
  BuildContext context, {
  String? current,
  bool Function(Folder folder)? isAllowed,
}) => context.sheet<Folder>((context) {
  final tree = FolderTree(context.read<CollectionCubit<Folder>>().items);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Move to', style: context.text.titleLarge),
      const SizedBox(height: 8),
      for (final (folder, depth) in tree.flatten())
        ListTile(
          contentPadding: EdgeInsets.only(left: depth * 24.0),
          leading: Icon(Icons.folder_rounded, color: Color(folder.colorValue)),
          title: Text(folder.name),
          trailing: folder.id == current
              ? const Icon(Icons.check_rounded)
              : null,
          enabled:
              folder.id != current && (isAllowed == null || isAllowed(folder)),
          onTap: () => context.pop(folder),
        ),
    ],
  );
});
