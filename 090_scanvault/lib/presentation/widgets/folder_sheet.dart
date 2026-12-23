import 'package:scanvault/core/core.dart';

import '../../domain/folder.dart';

/// Creates a folder inside [parentId], or edits [folder] when given.
class FolderSheet extends StatefulWidget {
  const FolderSheet({super.key, this.parentId, this.folder});

  final String? parentId;
  final Folder? folder;

  @override
  State<FolderSheet> createState() => _FolderSheetState();
}

class _FolderSheetState extends State<FolderSheet> {
  static const _colors = [
    0xFF0F766E,
    0xFF2563EB,
    0xFF4338CA,
    0xFFBE185D,
    0xFFB45309,
    0xFF4D7C0F,
    0xFF475569,
  ];

  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.folder?.name);
  late int _color = widget.folder?.colorValue ?? _colors.first;

  String? get _parentId => widget.folder?.parentId ?? widget.parentId;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _nameError(String? value) {
    final error = Validators.required(value);
    if (error != null) return error;
    final tree = FolderTree(context.read<CollectionCubit<Folder>>().items);
    return tree.isNameTaken(value!, _parentId, exceptId: widget.folder?.id)
        ? 'There is already a folder with this name'
        : null;
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Folder>>();
    final name = _name.text.trim();
    if (widget.folder case final folder?) {
      cubit.update(folder.copyWith(name: name, colorValue: _color));
    } else {
      cubit.add(
        Folder(
          id: newId(),
          name: name,
          colorValue: _color,
          parentId: _parentId,
        ),
      );
    }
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
          autofocus: true,
          maxLength: 30,
          validator: _nameError,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Name', counterText: ''),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final color in _colors)
              Semantics(
                button: true,
                selected: color == _color,
                label: 'Folder colour',
                child: GestureDetector(
                  onTap: () => setState(() => _color = color),
                  child: CircleAvatar(
                    radius: 19,
                    backgroundColor: color == _color
                        ? context.colors.onSurface
                        : Colors.transparent,
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: Color(color),
                    ),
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
