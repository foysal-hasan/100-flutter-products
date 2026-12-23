import 'package:wordsmith/core/core.dart';

import '../../domain/quiz.dart';
import '../../domain/word.dart';
import '../cubits/quiz_cubit.dart';
import 'editorial.dart';

const _green = Color(0xFF4D8B31);

class QuizQuestionView extends StatelessWidget {
  const QuizQuestionView({
    super.key,
    required this.question,
    required this.mode,
    required this.state,
  });

  final QuizQuestion question;
  final QuizMode mode;
  final QuizState state;

  @override
  Widget build(BuildContext context) {
    final isAnswered = state.answer != null;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            children: [
              Kicker(switch (mode) {
                QuizMode.meaning => 'Which word means',
                QuizMode.synonym => 'Closest in meaning to',
                QuizMode.gap => 'Which word fits',
                QuizMode.spelling => 'Spell the word that means',
              }),
              const SizedBox(height: 8),
              Text(
                question.prompt,
                style: mode == QuizMode.synonym
                    ? context.text.displaySmall
                    : context.text.headlineSmall,
              ),
              const SizedBox(height: 26),
              if (mode == QuizMode.spelling)
                _SpellingField(word: question.word, state: state)
              else
                for (final option in question.options)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _Option(
                      word: option,
                      isAnswer: option.id == question.word.id,
                      isChosen: option.id == state.answer,
                      isRevealed: isAnswered,
                    ),
                  ),
              if (isAnswered) ...[
                const SizedBox(height: 10),
                if (mode == QuizMode.gap)
                  Text(
                    '${question.word.term}: ${question.word.definition}',
                    style: context.text.bodyLarge,
                  )
                else
                  PullQuote(
                    question.word.example,
                    highlight: findUse(
                      question.word.example,
                      question.word.term,
                    ),
                  ),
              ],
            ],
          ),
        ),
        if (isAnswered)
          SafeArea(
            minimum: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: context.read<QuizCubit>().next,
                child: const Text('Continue'),
              ),
            ),
          ),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.word,
    required this.isAnswer,
    required this.isChosen,
    required this.isRevealed,
  });

  final Word word;
  final bool isAnswer;
  final bool isChosen;
  final bool isRevealed;

  @override
  Widget build(BuildContext context) {
    final tone = !isRevealed
        ? null
        : isAnswer
        ? _green
        : isChosen
        ? context.colors.error
        : null;
    return AppCard(
      color: tone?.withValues(alpha: 0.16),
      onTap: isRevealed ? null : () => context.read<QuizCubit>().choose(word),
      child: Row(
        children: [
          Expanded(child: Text(word.term, style: context.text.titleLarge)),
          if (tone != null)
            Icon(
              isAnswer ? Icons.check_rounded : Icons.close_rounded,
              color: tone,
            ),
        ],
      ),
    );
  }
}

class _SpellingField extends StatefulWidget {
  const _SpellingField({required this.word, required this.state});

  final Word word;
  final QuizState state;

  @override
  State<_SpellingField> createState() => _SpellingFieldState();
}

class _SpellingFieldState extends State<_SpellingField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_controller.text.trim().isEmpty) return;
    context.read<QuizCubit>().type(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final answered = widget.state.answer;
    if (answered != null) {
      final correct = widget.state.wasCorrect ?? false;
      final exact = checkSpelling(answered, widget.word.term) == Spelling.exact;
      final tone = correct ? _green : context.colors.error;
      return AppCard(
        color: tone.withValues(alpha: 0.14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.word.term, style: context.text.headlineMedium),
            const SizedBox(height: 4),
            Text(
              exact
                  ? 'Exactly right'
                  : correct
                  ? 'Accepted. You typed "$answered"'
                  : 'You typed "$answered"',
              style: context.text.bodyMedium,
            ),
          ],
        ),
      );
    }
    final term = widget.word.term;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          autofocus: true,
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          style: context.text.headlineSmall,
          decoration: InputDecoration(
            hintText: 'Starts with ${term[0]}, ${term.length} letters',
          ),
        ),
        const SizedBox(height: 14),
        FilledButton(onPressed: _submit, child: const Text('Check')),
      ],
    );
  }
}
