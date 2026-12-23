import 'package:mathsprint/core/core.dart';

import '../../domain/run.dart';
import 'style.dart';

/// Time of every answer, with the slowest one named.
class RunPace extends StatelessWidget {
  const RunPace({super.key, required this.run});

  final Run run;

  @override
  Widget build(BuildContext context) {
    final slowest = run.answers.reduce((a, b) => a.ms >= b.ms ? a : b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LineChart(
          height: 84,
          color: context.colors.tertiary,
          values: [for (final a in run.answers) a.ms / 1000],
        ),
        const SizedBox(height: 10),
        Text(
          'Longest pause: ${slowest.problem.solved}, '
          '${secondsLabel(slowest.ms / 1000)}',
          style: context.text.bodyMedium,
        ),
      ],
    );
  }
}

/// Every answer of a run.
class AnswerList extends StatelessWidget {
  const AnswerList({super.key, required this.answers});

  final List<Answer> answers;

  @override
  Widget build(BuildContext context) {
    // Misses first, then the slowest answers.
    final ordered = [...answers]
      ..sort((a, b) {
        if (a.isCorrect != b.isCorrect) return a.isCorrect ? 1 : -1;
        return b.ms.compareTo(a.ms);
      });
    return Card(
      child: Column(
        children: [
          for (final answer in ordered)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                spacing: 10,
                children: [
                  Icon(
                    answer.isCorrect
                        ? Icons.check_rounded
                        : Icons.close_rounded,
                    size: 20,
                    color: answer.isCorrect ? goodGreen : context.colors.error,
                  ),
                  Expanded(
                    child: Text(
                      answer.problem.solved,
                      style: context.text.titleSmall?.copyWith(fontSize: 16),
                    ),
                  ),
                  if (!answer.isCorrect)
                    Text(
                      '${answer.given}',
                      style: context.text.titleSmall?.copyWith(
                        color: context.colors.error,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  SizedBox(
                    width: 48,
                    child: Text(
                      secondsLabel(answer.ms / 1000),
                      textAlign: TextAlign.end,
                      style: context.text.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
