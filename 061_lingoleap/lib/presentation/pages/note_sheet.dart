import 'package:lingoleap/core/core.dart';

import '../../domain/word.dart';
import '../cubits/study_recorder.dart';

/// Writes a personal note on a word. Saving an empty note removes it.
class NoteSheet extends StatefulWidget {
  const NoteSheet({super.key, required this.wordId, required this.initial});

  final String wordId;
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

  void _save() {
    final text = _note.text.trim();
    saveMemory(
      context.read<CollectionCubit<WordMemory>>(),
      widget.wordId,
      (m) => m.copyWith(note: text),
    );
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Your note', style: context.text.titleLarge),
      const SizedBox(height: 14),
      TextField(
        controller: _note,
        autofocus: true,
        minLines: 3,
        maxLines: 5,
        maxLength: 200,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'What helps you remember it?',
        ),
      ),
      const SizedBox(height: 8),
      FilledButton(onPressed: _save, child: const Text('Save note')),
    ],
  );
}
