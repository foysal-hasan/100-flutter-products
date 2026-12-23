import 'package:artfolio/core/core.dart';

import '../../domain/gallery.dart';

/// Creates or edits a collection.
class FolioForm extends StatefulWidget {
  const FolioForm({super.key, this.folio});

  final Folio? folio;

  @override
  State<FolioForm> createState() => _FolioFormState();
}

class _FolioFormState extends State<FolioForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.folio?.name);
  late final _note = TextEditingController(text: widget.folio?.note);

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Folio>>();
    final folio = Folio(
      id: widget.folio?.id ?? newId(),
      name: _name.text.trim(),
      note: _note.text.trim(),
      artworkIds: widget.folio?.artworkIds ?? const [],
    );
    widget.folio == null ? cubit.add(folio) : cubit.update(folio);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          widget.folio == null ? 'New collection' : 'Edit collection',
          style: context.text.titleLarge,
        ),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          validator: Validators.required,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        TextFormField(
          controller: _note,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Note (optional)'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save collection')),
      ],
    ),
  );
}
