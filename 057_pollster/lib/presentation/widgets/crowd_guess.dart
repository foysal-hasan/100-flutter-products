import 'package:pollster/core/core.dart';

import '../../domain/ballot.dart';
import '../../domain/poll.dart';
import '../poll_actions.dart';
import '../poll_scope.dart';

/// Lets the user predict the winner before voting, and settles the bet later.
class CrowdGuess extends StatelessWidget {
  const CrowdGuess({super.key, required this.poll});

  final Poll poll;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final result = guessResult(poll, now);
    final isAsking = canGuess(poll, now, context.meId);
    if (!isAsking && result == GuessResult.none) return const SizedBox.shrink();
    final points = 10 * (poll.options.length - 1);
    final guess = poll.myGuess;
    final (icon, title) = switch (result) {
      _ when isAsking => (
        Icons.psychology_alt_rounded,
        'Who will win? Right guess: $points points',
      ),
      GuessResult.right => (
        Icons.auto_awesome_rounded,
        'You called it. +$points points',
      ),
      GuessResult.wrong => (
        Icons.sentiment_dissatisfied_rounded,
        'You guessed ${poll.options[guess!].label}. Not this time.',
      ),
      _ => (
        Icons.lock_clock_rounded,
        'Your guess: ${poll.options[guess!].label}',
      ),
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: context.colors.tertiary.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: context.text.titleSmall)),
            ],
          ),
          if (isAsking) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: Gap.sm,
              runSpacing: Gap.sm,
              children: [
                for (final (i, option) in poll.options.indexed)
                  ChoiceChip(
                    label: Text(
                      option.label,
                      style: TextStyle(
                        color: guess == i
                            ? context.colors.onPrimary
                            : context.colors.onSurface,
                      ),
                    ),
                    selected: guess == i,
                    onSelected: (_) => context.guess(poll, i),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
