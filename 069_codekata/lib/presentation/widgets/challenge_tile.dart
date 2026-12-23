import 'package:codekata/core/core.dart';

import '../../domain/challenge.dart';
import '../dojo_context.dart';
import '../pages/challenge_page.dart';

class ChallengeTile extends StatelessWidget {
  const ChallengeTile({super.key, required this.challenge, this.attempt});

  final Challenge challenge;
  final Attempt? attempt;

  @override
  Widget build(BuildContext context) {
    final c = challenge;
    final solved = attempt?.isSolved ?? false;
    final started = attempt != null && !solved;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: () => context.push<void>(ChallengePage(challengeId: c.id)),
        child: Row(
          children: [
            Icon(
              solved
                  ? Icons.check_circle_rounded
                  : started
                  ? Icons.timelapse_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: solved ? context.pass : context.colors.onSurfaceVariant,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.title, style: context.text.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    [
                      c.topic,
                      if (solved)
                        attempt!.runs == 1
                            ? 'solved in 1 run'
                            : 'solved in ${attempt!.runs} runs',
                      if (started) 'in progress',
                    ].join(', '),
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  c.difficulty.label,
                  style: context.text.labelLarge?.copyWith(
                    color: context.difficultyColor(c.difficulty),
                  ),
                ),
                Text(
                  solved
                      ? '+${pointsFor(c, attempt)}'
                      : '${c.difficulty.points} pts',
                  style: context.text.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
