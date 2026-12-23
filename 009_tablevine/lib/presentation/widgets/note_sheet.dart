import 'package:tablevine/core/core.dart';

import '../../domain/venue.dart';

class NoteSheet extends StatefulWidget {
  const NoteSheet({super.key, required this.venue});

  final Venue venue;

  @override
  State<NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<NoteSheet> {
  late final _note = TextEditingController(text: widget.venue.privateNote);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() {
    context.read<CollectionCubit<Venue>>().update(
      widget.venue.copyWith(privateNote: _note.text.trim()),
    );
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: Gap.lg,
    children: [
      Text('Private note', style: context.text.headlineSmall),
      TextField(
        controller: _note,
        autofocus: true,
        minLines: 3,
        maxLines: 5,
        maxLength: 160,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          hintText: 'Why do you want to go to ${widget.venue.name}?',
        ),
      ),
      SizedBox(
        width: double.infinity,
        child: FilledButton(onPressed: _save, child: const Text('Save note')),
      ),
    ],
  );
}
