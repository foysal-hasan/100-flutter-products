import 'package:mindbranch/core/core.dart';

import '../../domain/library.dart';
import '../../domain/mind_map.dart';
import '../map_context.dart';

/// Chooses the folder of [map]. Filing a map is not a content edit, so it
/// keeps its edit time and stays out of the undo history.
Future<void> moveToFolder(BuildContext context, MindMap map) async {
  final cubit = context.mapsCubit;
  final folderId = await context.sheet<String>(
    (context) => _FolderSheet(current: map.folderId),
  );
  if (folderId != null) await cubit.update(map.copyWith(folderId: folderId));
}

class _FolderSheet extends StatelessWidget {
  const _FolderSheet({required this.current});

  final String current;

  @override
  Widget build(BuildContext context) {
    final folders = context.watch<CollectionCubit<MapFolder>>().state.items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Move to folder', style: context.text.titleLarge),
        const SizedBox(height: 8),
        for (final (id, name, color) in [
          ('', 'No folder', context.colors.outline),
          for (final f in folders) (f.id, f.name, Color(f.color)),
        ])
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.folder_rounded, color: color),
            title: Text(name),
            trailing: id == current
                ? Icon(Icons.check_rounded, color: context.colors.primary)
                : null,
            onTap: () => context.pop(id),
          ),
      ],
    );
  }
}

/// Creates a folder, or edits [folder].
class FolderForm extends StatefulWidget {
  const FolderForm({super.key, this.folder});

  final MapFolder? folder;

  @override
  State<FolderForm> createState() => _FolderFormState();
}

class _FolderFormState extends State<FolderForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.folder?.name);
  late int _color = widget.folder?.color ?? nodePalette[4];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final taken = context.read<CollectionCubit<MapFolder>>().items.any(
      (f) =>
          f.id != widget.folder?.id &&
          f.name.toLowerCase() == value?.trim().toLowerCase(),
    );
    return Validators.required(value) ??
        (taken ? 'You already have this folder' : null);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<MapFolder>>();
    final folder = MapFolder(
      id: widget.folder?.id ?? newId(),
      name: _name.text.trim(),
      color: _color,
    );
    widget.folder == null ? cubit.add(folder) : cubit.update(folder);
    context.pop();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          widget.folder == null ? 'New folder' : 'Edit folder',
          style: context.text.titleLarge,
        ),
        TextFormField(
          controller: _name,
          maxLength: 24,
          validator: _validate,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        Wrap(
          children: [
            for (final (i, c) in nodePalette.indexed)
              IconButton(
                tooltip: 'Colour ${i + 1}',
                onPressed: () => setState(() => _color = c),
                icon: Icon(
                  c == _color ? Icons.check_circle_rounded : Icons.circle,
                  size: 32,
                  color: Color(c),
                ),
              ),
          ],
        ),
        FilledButton(onPressed: _save, child: const Text('Save folder')),
      ],
    ),
  );
}
