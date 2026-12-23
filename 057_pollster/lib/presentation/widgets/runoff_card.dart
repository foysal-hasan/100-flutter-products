import 'package:pollster/core/core.dart';

import '../../domain/poll.dart';
import '../../domain/tally.dart';

/// Steps through the elimination rounds of a ranked poll.
class RunoffCard extends StatefulWidget {
  const RunoffCard({super.key, required this.poll});

  final Poll poll;

  @override
  State<RunoffCard> createState() => _RunoffCardState();
}

class _RunoffCardState extends State<RunoffCard> {
  int _round = 0;

  @override
  Widget build(BuildContext context) {
    final poll = widget.poll;
    final result = runoff(poll);
    if (result.rounds.isEmpty) {
      return const AppCard(child: Text('Rounds appear after the first vote.'));
    }
    final index = _round.clamp(0, result.rounds.length - 1);
    final round = result.rounds[index];
    final isLast = index == result.rounds.length - 1;
    final dropped = round.eliminated;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChoiceChips<int>(
            values: [for (var i = 0; i < result.rounds.length; i++) i],
            selected: index,
            labelOf: (i) =>
                i == result.rounds.length - 1 ? 'Final' : 'Round ${i + 1}',
            onSelected: (i) => setState(() => _round = i),
          ),
          const SizedBox(height: Gap.lg),
          for (final (i, option) in poll.options.indexed)
            _RoundBar(
              label: option.label,
              votes: round.counts[i],
              share: round.active == 0
                  ? 0
                  : (round.counts[i] ?? 0) / round.active,
              isDropped: dropped == i,
              isWinner: isLast && result.winner == i,
              color: poll.category.color,
            ),
          const SizedBox(height: Gap.xs),
          Text(
            dropped != null
                ? '${poll.options[dropped].label} drops out. Its votes move to the next choice on each ballot.'
                : result.winner == null
                ? 'The last two are tied.'
                : '${poll.options[result.winner!].label} holds more than half of the votes.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundBar extends StatelessWidget {
  const _RoundBar({
    required this.label,
    required this.votes,
    required this.share,
    required this.isDropped,
    required this.isWinner,
    required this.color,
  });

  final String label;

  /// Null when the option left in an earlier round.
  final int? votes;
  final double share;
  final bool isDropped;
  final bool isWinner;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isOut = votes == null;
    return Opacity(
      opacity: isOut ? 0.4 : 1,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall?.copyWith(
                      decoration: isOut ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
                if (isDropped)
                  Pill('Out', color: context.colors.error)
                else if (isWinner)
                  const Icon(
                    Icons.emoji_events_rounded,
                    size: 18,
                    color: Color(0xFFD69E00),
                  ),
                const SizedBox(width: Gap.sm),
                Text(isOut ? '-' : Fmt.number(votes!)),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: share),
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutCubic,
                builder: (_, t, _) => LinearProgressIndicator(
                  minHeight: 10,
                  value: t,
                  color: isDropped ? context.colors.error : color,
                  backgroundColor: color.withValues(alpha: 0.12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
