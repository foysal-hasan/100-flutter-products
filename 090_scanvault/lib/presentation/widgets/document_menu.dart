import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../cubits/lock_cubit.dart';
import '../pages/vault_page.dart';
import 'common.dart';
import 'folder_picker.dart';

/// Overflow menu of a document: move, lock and delete.
class DocumentMenu extends StatelessWidget {
  const DocumentMenu({super.key, required this.document});

  final ScanDocument document;

  Future<void> _move(BuildContext context) async {
    final cubit = context.documents;
    final target = await pickFolder(context, current: document.folderId);
    if (target != null) cubit.update(document.copyWith(folderId: target.id));
  }

  void _toggleLock(BuildContext context) {
    if (!document.isLocked && !context.read<LockCubit>().state.hasPin) {
      context
        ..push<void>(const VaultPage())
        ..toast('Choose a PIN first, then lock the document');
      return;
    }
    context.documents.update(document.copyWith(isLocked: !document.isLocked));
    context
      ..pop<void>()
      ..toast(
        document.isLocked
            ? '${document.title} left the vault'
            : '${document.title} is now in the vault',
      );
  }

  void _delete(BuildContext context) => context
    ..binWithUndo([document])
    ..pop<void>();

  @override
  Widget build(BuildContext context) => PopupMenuButton<VoidCallback>(
    tooltip: 'More actions',
    onSelected: (action) => action(),
    itemBuilder: (_) => [
      PopupMenuItem(
        value: () => _move(context),
        child: const Text('Move to folder'),
      ),
      PopupMenuItem(
        value: () => _toggleLock(context),
        child: Text(document.isLocked ? 'Take out of vault' : 'Lock in vault'),
      ),
      PopupMenuItem(
        value: () => _delete(context),
        child: const Text('Move to bin'),
      ),
    ],
  );
}
