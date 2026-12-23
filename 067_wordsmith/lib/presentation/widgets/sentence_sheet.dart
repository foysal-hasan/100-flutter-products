import 'package:wordsmith/core/core.dart';

import '../../domain/sentence.dart';
import '../../domain/word.dart';
import '../book_context.dart';

/// Writes or edits a sentence that uses [word].
class SentenceSheet extends StatefulWidget {
  const SentenceSheet({super.key, required this.word, this.sentence});

  final Word word;
  final Sentence? sentence;

  static Future<void> show(
    BuildContext context,
    Word word, [
    Sentence? sentence,
  ]) =>
      context.sheet<void>((_) => SentenceSheet(word: word, sentence: sentence));

  @override
  State<SentenceSheet> createState() => _SentenceSheetState();
}

class _SentenceSheetState extends State<SentenceSheet> {
  late final _text = TextEditingController(text: widget.sentence?.text);
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    final error = checkSentence(_text.text, widget.word);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final cubit = context.read<CollectionCubit<Sentence>>();
    final sentence = Sentence(
      id: widget.sentence?.id ?? newId(),
      wordId: widget.word.id,
      text: _text.text.trim(),
      at: widget.sentence?.at ?? DateTime.now(),
    );
    widget.sentence == null ? cubit.add(sentence) : cubit.update(sentence);
    context
      ..pop<void>()
      ..toast('Sentence saved to your notebook');
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              'Write with "${widget.word.term.toLowerCase()}"',
              style: context.text.headlineSmall,
            ),
          ),
          if (widget.sentence case final s?)
            IconButton(
              tooltip: 'Delete sentence',
              onPressed: () {
                context
                  ..removeWithUndo(s, 'Sentence deleted')
                  ..pop<void>();
              },
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      const SizedBox(height: 4),
      Text(
        widget.word.definition,
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _text,
        autofocus: true,
        minLines: 3,
        maxLines: 6,
        maxLength: 240,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        decoration: InputDecoration(
          hintText: 'Something you would really say',
          errorText: _error,
        ),
      ),
      const SizedBox(height: 12),
      FilledButton(onPressed: _save, child: const Text('Save sentence')),
    ],
  );
}
