import 'package:keysafe/core/core.dart';

import '../../domain/item.dart';
import '../cubits/vault_controller.dart';
import '../widgets/vault_widgets.dart';

class FoldersPage extends StatelessWidget {
  const FoldersPage({super.key});

  Future<void> _delete(BuildContext context, Folder folder, int count) async {
    final confirmed = await context.confirm(
      title: 'Delete ${folder.name}?',
      message: count == 0
          ? 'The folder is empty.'
          : 'Its $count items stay in the vault without a folder.',
      action: 'Delete',
    );
    if (!confirmed || !context.mounted) return;
    VaultController.of(
      context,
    ).deleteFolder(folder, context.read<CollectionCubit<Folder>>());
  }

  @override
  Widget build(BuildContext context) {
    final items = context.watch<CollectionCubit<VaultItem>>().items;
    return Scaffold(
      appBar: AppBar(title: const Text('Folders')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.sheet<void>((_) => const _FolderForm()),
        icon: const Icon(Icons.create_new_folder_outlined),
        label: const Text('New folder'),
      ),
      body: CollectionView<Folder>(
        empty: const EmptyState(
          icon: Icons.folder_outlined,
          title: 'No folders yet',
          message: 'Group items by area of life, such as money or work.',
        ),
        builder: (context, folders) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          itemCount: folders.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final folder = folders[i];
            final count = items
                .where((item) => item.folderId == folder.id && !item.isInTrash)
                .length;
            return AppCard(
              padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
              onTap: () =>
                  context.sheet<void>((_) => _FolderForm(folder: folder)),
              child: Row(
                children: [
                  IconBadge(
                    Icons.folder_rounded,
                    color: folderColors[folder.color],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(folder.name, style: context.text.titleMedium),
                        Text(
                          '$count ${count == 1 ? 'item' : 'items'}',
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Delete ${folder.name}',
                    onPressed: () => _delete(context, folder, count),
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

class _FolderForm extends StatefulWidget {
  const _FolderForm({this.folder});

  final Folder? folder;

  @override
  State<_FolderForm> createState() => _FolderFormState();
}

class _FolderFormState extends State<_FolderForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.folder?.name);
  late int _color = widget.folder?.color ?? 0;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Folder>>();
    final folder = Folder(
      id: widget.folder?.id ?? newId(),
      name: _name.text.trim(),
      color: _color,
    );
    widget.folder == null ? cubit.add(folder) : cubit.update(folder);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Text(
          widget.folder == null ? 'New folder' : 'Edit folder',
          style: context.text.titleLarge,
        ),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Name'),
          validator: (v) => folderNameError(
            v ?? '',
            context.read<CollectionCubit<Folder>>().items,
            ignoreId: widget.folder?.id,
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final (i, color) in folderColors.indexed)
              Semantics(
                button: true,
                selected: i == _color,
                label: 'Colour ${i + 1}',
                child: InkResponse(
                  onTap: () => setState(() => _color = i),
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: color,
                    child: i == _color
                        ? const Icon(Icons.check_rounded, color: Colors.white)
                        : null,
                  ),
                ),
              ),
          ],
        ),
        FilledButton(onPressed: _save, child: const Text('Save folder')),
      ],
    ),
  );
}
