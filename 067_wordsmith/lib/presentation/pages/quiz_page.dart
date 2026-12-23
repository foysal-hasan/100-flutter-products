import 'dart:math';

import 'package:wordsmith/core/core.dart';

import '../../domain/quiz.dart';
import '../../domain/word.dart';
import '../cubits/quiz_cubit.dart';
import '../cubits/settings_cubit.dart';
import '../cubits/study_recorder.dart';
import '../widgets/quiz_question_view.dart';
import '../widgets/word_tile.dart';

class QuizPage extends StatelessWidget {
  const QuizPage({
    super.key,
    required this.questions,
    required this.mode,
    required this.source,
  });

  final List<QuizQuestion> questions;
  final QuizMode mode;
  final String source;

  /// Builds a quiz and opens it. With [replace] it takes the place of the
  /// current route.
  static void start(
    BuildContext context, {
    required List<Word> pool,
    required String source,
    required QuizMode mode,
    int count = 10,
    bool replace = false,
  }) {
    final page = QuizPage(
      questions: buildQuiz(
        pool,
        context.read<CollectionCubit<Word>>().items,
        Random(),
        mode: mode,
        count: count,
      ),
      mode: mode,
      source: source,
    );
    final route = MaterialPageRoute<void>(builder: (_) => page);
    final navigator = Navigator.of(context);
    replace ? navigator.pushReplacement(route) : navigator.push(route);
  }

  @override
  Widget build(BuildContext context) => BlocProvider<QuizCubit>(
    create: (context) => QuizCubit(
      questions: questions,
      mode: mode,
      source: source,
      recorder: StudyRecorder.of(context),
      results: context.read<CollectionCubit<QuizResult>>(),
      forgiveTypos: context.read<ReaderSettingsCubit>().state.forgiveTypos,
    ),
    child: BlocBuilder<QuizCubit, QuizState>(
      builder: (context, state) {
        final quiz = context.read<QuizCubit>();
        return Scaffold(
          appBar: AppBar(
            leading: CloseButton(onPressed: () => context.pop<void>()),
            title: Text(
              quiz.isFinished
                  ? 'Results'
                  : '${state.index + 1} of ${questions.length}',
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(4),
              child: LinearProgressIndicator(
                value: state.index / questions.length,
                minHeight: 4,
              ),
            ),
          ),
          body: quiz.isFinished
              ? _Results(quiz: quiz, missed: state.missed)
              : QuizQuestionView(
                  key: ValueKey(state.index),
                  question: questions[state.index],
                  mode: mode,
                  state: state,
                ),
        );
      },
    ),
  );
}

class _Results extends StatelessWidget {
  const _Results({required this.quiz, required this.missed});

  final QuizCubit quiz;
  final List<Word> missed;

  @override
  Widget build(BuildContext context) {
    final total = quiz.questions.length;
    final ratio = quiz.score / total;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      children: [
        Text(switch (ratio) {
          1 => 'A perfect round',
          >= 0.8 => 'Very nearly',
          >= 0.5 => 'Good groundwork',
          _ => 'Worth another look',
        }, style: context.text.displaySmall),
        const SizedBox(height: 6),
        Text(
          '${quiz.score} of $total correct in ${quiz.mode.label.toLowerCase()}, ${quiz.source}',
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 18),
        LinearProgressIndicator(value: ratio, minHeight: 6),
        if (missed.isNotEmpty) ...[
          const SectionHeader('Back in today\'s review'),
          for (final w in missed) WordTile(word: w),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: () => QuizPage.start(
              context,
              pool: missed,
              source: quiz.source,
              mode: quiz.mode,
              replace: true,
            ),
            child: Text(
              missed.length == 1
                  ? 'Retry the missed word'
                  : 'Retry ${missed.length} missed words',
            ),
          ),
          const SizedBox(height: 12),
        ] else
          const SizedBox(height: 28),
        FilledButton(
          onPressed: () => context.pop(),
          child: const Text('Finish'),
        ),
      ],
    );
  }
}
