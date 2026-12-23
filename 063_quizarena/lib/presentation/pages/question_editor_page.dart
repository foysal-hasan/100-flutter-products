import 'package:quizarena/core/core.dart';

import '../../domain/question.dart';

/// Writes one question. Pops with the finished [Question].
class QuestionEditorPage extends StatefulWidget {
  const QuestionEditorPage({super.key, required this.category, this.question});

  final QuizCategory category;
  final Question? question;

  @override
  State<QuestionEditorPage> createState() => _QuestionEditorPageState();
}

class _QuestionEditorPageState extends State<QuestionEditorPage> {
  late final _text = TextEditingController(text: widget.question?.text);
  late final _why = TextEditingController(text: widget.question?.explanation);
  late final _options = [
    for (var i = 0; i < 4; i++)
      TextEditingController(text: widget.question?.options[i]),
  ];
  late int _answer = widget.question?.answer ?? 0;
  late Difficulty _difficulty = widget.question?.difficulty ?? Difficulty.easy;
  String? _problem;

  @override
  void dispose() {
    for (final controller in [_text, _why, ..._options]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _save() {
    final question = Question(
      id: widget.question?.id ?? newId(),
      category: widget.category,
      difficulty: _difficulty,
      text: _text.text.trim(),
      options: [for (final o in _options) o.text.trim()],
      answer: _answer,
      explanation: _why.text.trim(),
    );
    final problem = question.problem;
    if (problem != null) {
      setState(() => _problem = problem);
    } else {
      context.pop(question);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.question == null ? 'New question' : 'Edit question'),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        TextField(
          controller: _text,
          minLines: 2,
          maxLines: 4,
          maxLength: 140,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Question'),
        ),
        const SectionHeader(
          'Answers',
          padding: EdgeInsets.only(top: 8, bottom: 4),
        ),
        Text(
          'Mark the right one.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        RadioGroup<int>(
          groupValue: _answer,
          onChanged: (i) => setState(() => _answer = i ?? _answer),
          child: Column(
            spacing: 10,
            children: [
              for (final (i, controller) in _options.indexed)
                Row(
                  children: [
                    Semantics(
                      label: 'Answer ${i + 1} is right',
                      child: Radio<int>(value: i),
                    ),
                    Expanded(
                      child: TextField(
                        controller: controller,
                        maxLength: 60,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          labelText: 'Answer ${String.fromCharCode(65 + i)}',
                          counterText: '',
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SectionHeader('Difficulty'),
        ChoiceChips<Difficulty>(
          values: Difficulty.values,
          selected: _difficulty,
          labelOf: (d) => d.label,
          onSelected: (d) => setState(() => _difficulty = d),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _why,
          maxLines: 2,
          maxLength: 160,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Explanation (optional)',
          ),
        ),
        if (_problem != null)
          Text(
            _problem!,
            style: context.text.titleSmall?.copyWith(
              color: context.colors.error,
            ),
          ),
      ],
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: FilledButton(onPressed: _save, child: const Text('Save question')),
    ),
  );
}
