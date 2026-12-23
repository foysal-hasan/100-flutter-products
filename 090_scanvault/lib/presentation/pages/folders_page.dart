import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../../domain/folder.dart';
import '../widgets/folder_card.dart';
import '../widgets/folder_sheet.dart';
import '../widgets/scan_button.dart';
import 'vault_page.dart';

class FoldersPage extends StatelessWidget {
  const FoldersPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Folders'),
      actions: [
        IconButton(
          tooltip: 'New folder',
          onPressed: () => context.sheet<void>((_) => const FolderSheet()),
          icon: const Icon(Icons.create_new_folder_outlined),
        ),
      ],
    ),
    floatingActionButton: const ScanButton(heroTag: 'folders_scan'),
    body: CollectionView<Folder>(
      empty: EmptyState(
        icon: Icons.folder_open_rounded,
        title: 'No folders yet',
        message: 'Create one to keep papers together.',
        actionLabel: 'New folder',
        onAction: () => context.sheet<void>((_) => const FolderSheet()),
      ),
      builder: (context, folders) {
        final locked = context
            .watch<CollectionCubit<ScanDocument>>()
            .items
            .where((d) => d.isLocked && !d.isDeleted)
            .length;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            FolderGrid(folders: FolderTree(folders).childrenOf(null)),
            const SizedBox(height: 14),
            AppCard(
              color: const Color(0xFF12302C),
              onTap: () => context.push<void>(const VaultPage()),
              child: Row(
                children: [
                  const Icon(Icons.lock_rounded, color: Colors.white),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Vault',
                          style: context.text.titleMedium?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          locked == 0
                              ? 'Hide papers behind a PIN'
                              : '$locked hidden behind your PIN',
                          style: context.text.bodyMedium?.copyWith(
                            color: const Color(0xFFB9D3CE),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: Colors.white),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}
