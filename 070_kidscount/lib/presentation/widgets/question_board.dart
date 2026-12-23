import 'dart:math';

import 'package:kidscount/core/core.dart';

import '../../domain/level.dart';
import '../../domain/question.dart';
import '../cubits/question_cubit.dart';
import '../cubits/settings_cubit.dart';
import '../family_context.dart';
import 'buddy.dart';
import 'countable.dart';
import 'game_frame.dart';
import 'scene_view.dart';
import 'shape_view.dart';

/// Picture questions with large answers.
class QuestionBoard extends StatelessWidget {
  const QuestionBoard({
    super.key,
    required this.level,
    required this.random,
    required this.onFinished,
  });

  final Level level;
  final Random random;
  final void Function(int correct, int total, List<String> mistakes) onFinished;

  @override
  Widget build(BuildContext context) => BlocProvider<QuestionCubit>(
    create: (context) {
      final settings = context.read<FamilySettingsCubit>().state;
      final questions = buildQuestions(level, random, count: settings.rounds);
      return QuestionCubit(
        questions,
        showAnswerAfter: settings.showAnswerAfter,
        onFinished: (correct, mistakes) =>
            onFinished(correct, questions.length, mistakes),
      );
    },
    child: BlocBuilder<QuestionCubit, QuestionState>(
      builder: (context, state) {
        final cubit = context.read<QuestionCubit>();
        final question = cubit.current;
        final color = skillColor(level.skill);
        return GameFrame(
          color: color,
          prompt: question.prompt,
          steps: cubit.questions.length,
          done: state.results.length,
          mood: state.isSolved
              ? Mood.cheer
              : state.wrong.isEmpty
              ? Mood.happy
              : Mood.thinking,
          child: Column(
            children: [
              if (question.scene is! NoScene)
                Expanded(
                  flex: 5,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SceneView(question.scene, color: color),
                    ),
                  ),
                ),
              Expanded(
                flex: question.scene is NoScene
                    ? 1
                    : question.options.length == 3
                    ? 3
                    : 6,
                child: _Answers(
                  key: ValueKey(state.index),
                  question: question,
                  state: state,
                  color: color,
                  showsAnswer: cubit.showsAnswer,
                  onChoose: (option) {
                    final right = cubit.choose(option);
                    if (right != null) context.buzz(strong: right);
                  },
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

class _Answers extends StatelessWidget {
  const _Answers({
    super.key,
    required this.question,
    required this.state,
    required this.color,
    required this.showsAnswer,
    required this.onChoose,
  });

  final Question question;
  final QuestionState state;
  final Color color;
  final bool showsAnswer;
  final ValueChanged<int> onChoose;

  @override
  Widget build(BuildContext context) {
    final options = question.options;
    // Three patterns or two groups fill whole rows, four answers a square.
    final perRow = options.length == 3
        ? 3
        : question.style == AnswerStyle.group
        ? 1
        : 2;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        spacing: 14,
        children: [
          for (var row = 0; row * perRow < options.length; row++)
            Expanded(
              child: Row(
                spacing: 14,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final option in options.skip(row * perRow).take(perRow))
                    Expanded(child: _answer(context, option)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _answer(BuildContext context, int option) {
    final isAnswer = option == question.answer;
    final isRight = state.isSolved && isAnswer;
    final isOut = state.wrong.contains(option) || state.isSolved && !isAnswer;
    final isHint = showsAnswer && isAnswer && !state.isSolved;
    return AnimatedOpacity(
      key: ValueKey(isAnswer ? 'answer' : 'wrong_$option'),
      duration: const Duration(milliseconds: 200),
      opacity: isOut ? 0.25 : 1,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isRight
              ? const Color(0xFFBBF7D0)
              : context.colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            width: isRight || isHint ? 5 : 3,
            color: isRight || isHint
                ? Play.green
                : color.withValues(alpha: 0.35),
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(26),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: isOut ? null : () => onChoose(option),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: switch (question.style) {
                    AnswerStyle.number => Text(
                      '$option',
                      style: context.text.displayLarge?.copyWith(
                        color: isRight ? const Color(0xFF14532D) : null,
                      ),
                    ),
                    AnswerStyle.shape => Semantics(
                      label: shapeNames[option],
                      child: ShapeView(option, size: 96),
                    ),
                    AnswerStyle.group => CountableGroup(
                      count: option,
                      object: question.object,
                      size: 72,
                    ),
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
