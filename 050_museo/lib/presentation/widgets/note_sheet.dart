import 'package:museo/core/core.dart';

import '../../domain/museum.dart';
import '../../domain/tour.dart';
import 'bits.dart';

/// Writes, edits or deletes the note of a work.
class NoteSheet extends StatefulWidget {
  const NoteSheet({super.key, required this.artwork, this.existing});

  final Artwork artwork;
  final ArtNote? existing;

  @override
  State<NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<NoteSheet> {
  final _form = GlobalKey<FormState>();
  late final _text = TextEditingController(text: widget.existing?.text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<ArtNote>>();
    final note = ArtNote(
      id: widget.artwork.id,
      text: _text.text.trim(),
      date: DateTime.now(),
    );
    widget.existing == null ? cubit.add(note) : cubit.update(note);
    context.pop<void>();
  }

  void _delete(ArtNote note) {
    final cubit = context.read<CollectionCubit<ArtNote>>()..remove(note.id);
    showUndo(context, 'Note deleted', () => cubit.add(note));
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Gap.lg,
        children: [
          Text(widget.artwork.title, style: context.text.titleLarge),
          TextFormField(
            controller: _text,
            autofocus: true,
            minLines: 4,
            maxLines: 8,
            maxLength: 400,
            textCapitalization: TextCapitalization.sentences,
            validator: Validators.required,
            decoration: const InputDecoration(
              hintText: 'What do you want to remember?',
            ),
          ),
          FilledButton(onPressed: _save, child: const Text('Save note')),
          if (existing != null)
            TextButton(
              onPressed: () => _delete(existing),
              child: Text(
                'Delete note',
                style: TextStyle(color: context.colors.error),
              ),
            ),
        ],
      ),
    );
  }
}
