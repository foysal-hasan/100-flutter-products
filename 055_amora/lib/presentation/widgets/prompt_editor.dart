import 'package:amora/core/core.dart';

import '../../domain/profile.dart';

/// Picks a question and answers it. Pops with the answer.
class PromptEditor extends StatefulWidget {
  const PromptEditor({super.key, this.current, required this.taken});

  final PromptAnswer? current;

  /// Questions already used by other prompts.
  final Set<String> taken;

  @override
  State<PromptEditor> createState() => _PromptEditorState();
}

class _PromptEditorState extends State<PromptEditor> {
  final _form = GlobalKey<FormState>();
  late final _text = TextEditingController(text: widget.current?.text);
  late final _questions = [
    for (final q in promptQuestions)
      if (!widget.taken.contains(q)) q,
  ];
  late var _question = widget.current?.question ?? _questions.first;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          initialValue: _question,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Prompt'),
          items: [
            for (final question in _questions)
              DropdownMenuItem(value: question, child: Text(question)),
          ],
          onChanged: (v) => _question = v!,
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _text,
          autofocus: true,
          minLines: 3,
          maxLines: 5,
          maxLength: PromptAnswer.maxLength,
          validator: (v) => (v ?? '').trim().length < 5
              ? 'Give people something to ask about'
              : null,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Your answer',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () {
            if (!_form.currentState!.validate()) return;
            context.pop(
              PromptAnswer(question: _question, text: _text.text.trim()),
            );
          },
          child: const Text('Done'),
        ),
      ],
    ),
  );
}
