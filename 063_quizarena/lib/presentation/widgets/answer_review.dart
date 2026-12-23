import 'package:quizarena/core/core.dart';

import '../../domain/game_record.dart';
import '../../domain/question.dart';
import '../arena_context.dart';
import '../cubits/player_cubit.dart';
import 'category_style.dart';

class SaveButton extends StatelessWidget {
  const SaveButton({super.key, required this.questionId});

  final String questionId;

  @override
  Widget build(BuildContext context) {
    final isSaved = context.watchPlayer.savedIds.contains(questionId);
    return IconButton(
      tooltip: isSaved ? 'Remove from saved' : 'Save question',
      visualDensity: VisualDensity.compact,
      onPressed: () =>
          context.read<PlayerCubit>().change((p) => p.toggleSaved(questionId)),
      icon: Icon(
        isSaved ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
        color: isSaved ? context.colors.tertiary : null,
      ),
    );
  }
}

/// Question with the given and the right answer.
class AnswerReview extends StatelessWidget {
  const AnswerReview({super.key, required this.answer});

  final GivenAnswer answer;

  @override
  Widget build(BuildContext context) {
    final question = context.findQuestion(answer.questionId);
    if (question == null) {
      return const AppCard(child: Text('This question was deleted.'));
    }
    final picked = answer.picked;
    return QuestionCard(
      question: question,
      isCorrect: answer.isCorrect,
      note: answer.isCorrect
          ? '+${answer.points}'
          : picked == null
          ? 'No answer'
          : 'You: ${question.options[picked]}',
    );
  }
}

class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.question,
    this.isCorrect,
    this.note,
  });

  final Question question;

  /// Null outside of a game.
  final bool? isCorrect;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.onSurfaceVariant;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: switch (isCorrect) {
              null => CategoryBadge(question.category, size: 30),
              true => const Icon(Icons.check_circle_rounded, color: goodColor),
              false => const Icon(Icons.cancel_rounded, color: badColor),
            },
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 5,
              children: [
                Text(question.text, style: context.text.titleSmall),
                Text.rich(
                  TextSpan(
                    text: question.answerText,
                    style: TextStyle(
                      color: readable(context, goodColor),
                      fontWeight: FontWeight.w600,
                    ),
                    children: [
                      if (note != null)
                        TextSpan(
                          text: '   $note',
                          style: TextStyle(
                            color: muted,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                    ],
                  ),
                ),
                if (question.explanation.isNotEmpty)
                  Text(
                    question.explanation,
                    style: context.text.bodySmall?.copyWith(
                      color: muted,
                      height: 1.4,
                    ),
                  ),
              ],
            ),
          ),
          SaveButton(questionId: question.id),
        ],
      ),
    );
  }
}
