import 'package:wordsmith/core/core.dart';

import '../../domain/word.dart';

/// Adds a personal entry, or edits one.
class WordFormPage extends StatefulWidget {
  const WordFormPage({super.key, this.word});

  final Word? word;

  @override
  State<WordFormPage> createState() => _WordFormPageState();
}

class _WordFormPageState extends State<WordFormPage> {
  final _form = GlobalKey<FormState>();
  late final _term = TextEditingController(text: widget.word?.term);
  late final _phonetic = TextEditingController(text: widget.word?.phonetic);
  late final _definition = TextEditingController(text: widget.word?.definition);
  late final _example = TextEditingController(text: widget.word?.example);
  late final _synonyms = TextEditingController(
    text: widget.word?.synonyms.join(', '),
  );
  late String _type = widget.word?.partOfSpeech ?? 'adjective';
  late WordLevel _level = widget.word?.level ?? WordLevel.c1;

  @override
  void dispose() {
    for (final c in [_term, _phonetic, _definition, _example, _synonyms]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _validateTerm(String? value) {
    final term = value?.trim().toLowerCase();
    final exists = context.read<CollectionCubit<Word>>().items.any(
      (w) => w.id != widget.word?.id && w.term.toLowerCase() == term,
    );
    return Validators.required(value) ??
        (exists ? 'This word is already in the dictionary' : null);
  }

  String? _validateExample(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty || findUse(text, _term.text) != null) return null;
    return 'The example should use the word';
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final raw = _term.text.trim();
    final word = Word(
      id: widget.word?.id ?? newId(),
      term: raw[0].toUpperCase() + raw.substring(1),
      phonetic: _phonetic.text.trim(),
      partOfSpeech: _type,
      definition: _definition.text.trim(),
      example: _example.text.trim(),
      origin: widget.word?.origin ?? '',
      level: _level,
      synonyms: _synonyms.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      isCustom: true,
    );
    final cubit = context.read<CollectionCubit<Word>>();
    widget.word == null ? cubit.add(word) : cubit.update(word);
    context
      ..pop<void>()
      ..toast('${word.term} saved');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.word == null ? 'New entry' : 'Edit entry'),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          TextFormField(
            controller: _term,
            validator: _validateTerm,
            style: context.text.headlineSmall,
            decoration: const InputDecoration(labelText: 'Word'),
          ),
          const SizedBox(height: 14),
          ChoiceChips<String>(
            values: Word.partsOfSpeech,
            selected: _type,
            onSelected: (t) => setState(() => _type = t),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _definition,
            validator: Validators.required,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Meaning'),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _example,
            validator: _validateExample,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Example sentence'),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _synonyms,
            decoration: const InputDecoration(
              labelText: 'Synonyms, separated by commas',
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _phonetic,
            decoration: const InputDecoration(
              labelText: 'Pronunciation, like ih-FEM-er-ul',
            ),
          ),
          const SizedBox(height: 14),
          ChoiceChips<WordLevel>(
            values: WordLevel.values,
            selected: _level,
            labelOf: (l) => '${l.label} ${l.description}',
            onSelected: (l) => setState(() => _level = l),
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _save, child: const Text('Save entry')),
        ],
      ),
    ),
  );
}
