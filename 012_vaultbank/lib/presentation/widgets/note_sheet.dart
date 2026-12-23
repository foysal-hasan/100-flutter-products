import 'package:vaultbank/core/core.dart';

/// Edits a private note. Pops the trimmed text, which may be empty.
class NoteSheet extends StatefulWidget {
  const NoteSheet({super.key, required this.initial});

  final String initial;

  @override
  State<NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<NoteSheet> {
  late final _note = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Note', style: context.text.titleLarge),
      const SizedBox(height: Gap.lg),
      TextField(
        controller: _note,
        autofocus: true,
        maxLength: 80,
        maxLines: 2,
        decoration: const InputDecoration(hintText: 'Only you can see this'),
      ),
      const SizedBox(height: Gap.sm),
      FilledButton(
        onPressed: () => context.pop(_note.text.trim()),
        child: const Text('Save note'),
      ),
    ],
  );
}
