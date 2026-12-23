import 'package:comicverse/core/core.dart';

import '../../domain/library.dart';
import '../cubits/library_actions.dart';
import '../widgets/copy_tile.dart';
import '../widgets/ink.dart';
import '../widgets/library_view.dart';

/// Contents of one storage box.
class BoxPage extends StatelessWidget {
  const BoxPage({super.key, required this.id});

  final String id;

  Future<void> _delete(BuildContext context, Library library) async {
    final boxes = context.read<CollectionCubit<StorageBox>>();
    final actions = LibraryActions.of(context);
    final contents = library.copies.where((c) => c.boxId == id).toList();
    final confirmed = await context.confirm(
      title: 'Delete this box?',
      message: contents.isEmpty
          ? null
          : 'Its ${contents.length} comics stay in your longbox as unfiled.',
      action: 'Delete',
    );
    if (!confirmed) return;
    for (final copy in contents) {
      actions.updateCopy(copy.fileIn(null));
    }
    boxes.remove(id);
    if (context.mounted) context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final library = context.watchLibrary();
    final box = library.boxOf(id);
    if (box == null) return Scaffold(appBar: AppBar());
    final copies = library.copies.where((c) => c.boxId == id).toList()
      ..sort((a, b) => a.ref.key.compareTo(b.ref.key));
    return Scaffold(
      appBar: AppBar(
        title: Text(box.name),
        actions: [
          IconButton(
            tooltip: 'Edit box',
            onPressed: () => context.sheet<void>((_) => BoxFormSheet(box: box)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete box',
            onPressed: () => _delete(context, library),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: library.isBoxFull(box)
            ? null
            : () => context.sheet<void>((_) => _FileSheet(box: box)),
        icon: const Icon(Icons.move_to_inbox_rounded),
        label: Text(library.isBoxFull(box) ? 'Box is full' : 'File comics'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 12, 96),
        children: [
          InkPanel(
            child: Row(
              children: [
                Expanded(
                  child: Figure(
                    label: box.location,
                    value: '${copies.length} of ${box.capacity}',
                  ),
                ),
                Expanded(
                  child: Figure(
                    label: 'guide value',
                    value: Fmt.money(library.totalValue(copies) / 100),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (copies.isEmpty)
            const EmptyState(
              icon: Icons.inbox_outlined,
              title: 'Nothing filed here',
              message: 'Move unfiled comics in with the button below.',
            ),
          for (final copy in copies)
            Dismissible(
              key: ValueKey(copy.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                color: context.colors.primary,
                child: Text(
                  'Unfile',
                  style: context.text.labelLarge?.copyWith(
                    color: context.colors.onPrimary,
                  ),
                ),
              ),
              onDismissed: (_) {
                final actions = LibraryActions.of(context)
                  ..updateCopy(copy.fileIn(null));
                context.undoable(
                  'Moved out of ${box.name}',
                  () => actions.updateCopy(copy),
                );
              },
              child: CopyTile(library: library, copy: copy),
            ),
        ],
      ),
    );
  }
}

/// Moves unfiled copies into [box] until it is full.
class _FileSheet extends StatelessWidget {
  const _FileSheet({required this.box});

  final StorageBox box;

  @override
  Widget build(BuildContext context) {
    final library = context.watchLibrary();
    final loose = library.copies
        .where((c) => library.boxOf(c.boxId) == null)
        .toList();
    final free = box.capacity - library.inBox(box.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('File into ${box.name}', style: context.text.titleLarge),
        Text('$free slots free'),
        const SizedBox(height: 10),
        if (loose.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Text('Every comic you own already has a box.'),
          ),
        for (final copy in loose)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              '${library.seriesOf(copy.ref.seriesId)?.title} '
              '#${copy.ref.issue}',
            ),
            subtitle: Text(copy.grade.label),
            trailing: TextButton(
              onPressed: free > 0
                  ? () => LibraryActions.of(
                      context,
                    ).updateCopy(copy.fileIn(box.id))
                  : null,
              child: const Text('File'),
            ),
          ),
      ],
    );
  }
}

class BoxFormSheet extends StatefulWidget {
  const BoxFormSheet({super.key, this.box});

  final StorageBox? box;

  @override
  State<BoxFormSheet> createState() => _BoxFormSheetState();
}

class _BoxFormSheetState extends State<BoxFormSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.box?.name);
  late final _location = TextEditingController(text: widget.box?.location);
  late final _capacity = TextEditingController(
    text: '${widget.box?.capacity ?? 150}',
  );

  @override
  void dispose() {
    _name.dispose();
    _location.dispose();
    _capacity.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final box = StorageBox(
      id: widget.box?.id ?? newId(),
      name: _name.text.trim(),
      location: _location.text.trim(),
      capacity: int.parse(_capacity.text.trim()),
    );
    final boxes = context.read<CollectionCubit<StorageBox>>();
    widget.box == null ? boxes.add(box) : boxes.update(box);
    context.pop<void>();
  }

  String? _capacityError(String? value) {
    final count = int.tryParse(value?.trim() ?? '');
    if (count == null || count < 1) return 'Enter a whole number above zero';
    final stored = widget.box == null
        ? 0
        : context
              .read<CollectionCubit<Copy>>()
              .items
              .where((c) => c.boxId == widget.box!.id)
              .length;
    return count < stored ? 'It already holds $stored comics' : null;
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          widget.box == null ? 'New box' : 'Edit box',
          style: context.text.titleLarge,
        ),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          validator: Validators.required,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        TextFormField(
          controller: _location,
          textCapitalization: TextCapitalization.sentences,
          validator: Validators.required,
          decoration: const InputDecoration(labelText: 'Where it is kept'),
        ),
        TextFormField(
          controller: _capacity,
          keyboardType: TextInputType.number,
          validator: _capacityError,
          decoration: const InputDecoration(labelText: 'Comics it can hold'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save box')),
      ],
    ),
  );
}
