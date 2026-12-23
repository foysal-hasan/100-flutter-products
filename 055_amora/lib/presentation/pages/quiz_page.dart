import 'package:amora/core/core.dart';

import '../../domain/compatibility.dart';
import '../widgets/lookups.dart';

/// Eight quick questions behind the match score. Answers can be changed.
class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  late final _answers = {...context.readMe().quiz};
  late int _index = _firstOpen();

  int _firstOpen() {
    final open = quizQuestions.indexWhere((q) => !_answers.containsKey(q.id));
    return open < 0 ? 0 : open;
  }

  void _answer(int option) {
    final question = quizQuestions[_index];
    setState(() => _answers[question.id] = option);
    context.read<OwnCubit>().update(
      context.readMe().copyWith(quiz: {..._answers}),
    );
    if (_index < quizQuestions.length - 1) {
      setState(() => _index++);
    } else {
      context
        ..pop()
        ..toast('Your matches are scored with ${_answers.length} answers');
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = quizQuestions[_index];
    return Scaffold(
      appBar: AppBar(
        title: Text('${_index + 1} of ${quizQuestions.length}'),
        actions: [
          TextButton(
            onPressed: _index == quizQuestions.length - 1
                ? () => context.pop()
                : () => setState(() => _index++),
            child: const Text('Skip'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
        children: [
          LinearProgressIndicator(
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            value: (_index + 1) / quizQuestions.length,
            backgroundColor: context.colors.outlineVariant,
          ),
          const SizedBox(height: 36),
          Text(question.text, style: context.text.headlineMedium),
          const SizedBox(height: 24),
          for (final (i, option) in question.options.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                color: _answers[question.id] == i
                    ? context.colors.primary.withValues(alpha: 0.14)
                    : null,
                padding: const EdgeInsets.all(20),
                onTap: () => _answer(i),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(option, style: context.text.titleMedium),
                    ),
                    if (_answers[question.id] == i)
                      Icon(
                        Icons.check_circle_rounded,
                        semanticLabel: 'Your answer',
                        color: context.colors.primary,
                      ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          Text(
            'Only used to compare answers. Nobody sees what you picked.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (_index > 0)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => setState(() => _index--),
                child: const Text('Back'),
              ),
            ),
        ],
      ),
    );
  }
}
