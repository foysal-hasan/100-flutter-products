import 'package:tickerly/core/core.dart';

/// Edits the reasoning behind a trade. Pops the trimmed text.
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
      Text('Your reasoning', style: context.text.titleLarge),
      const SizedBox(height: Gap.lg),
      TextField(
        controller: _note,
        autofocus: true,
        minLines: 2,
        maxLines: 4,
        maxLength: 120,
        decoration: const InputDecoration(hintText: 'Why did you trade?'),
      ),
      const SizedBox(height: Gap.sm),
      FilledButton(
        onPressed: () => context.pop(_note.text.trim()),
        child: const Text('Save'),
      ),
    ],
  );
}
