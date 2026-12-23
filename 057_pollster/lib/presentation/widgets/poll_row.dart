import 'package:pollster/core/core.dart';

import '../../domain/ballot.dart';
import '../../domain/poll.dart';
import '../../domain/tally.dart';
import '../pages/poll_page.dart';
import '../poll_scope.dart';

/// List entry with a miniature of the results when they are visible.
class PollRow extends StatelessWidget {
  const PollRow({super.key, required this.poll});

  final Poll poll;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isOpen = poll.isOpen(now);
    final visible = resultsVisible(poll, now, context.meId);
    final leader = visible ? poll.leader : null;
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.md),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: () => context.push<void>(PollPage(pollId: poll.id)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox.square(
              dimension: 52,
              child: ArtTile(
                color: poll.category.color,
                icon: poll.category.icon,
                seed: poll.id.hashCode % 97,
                radius: 16,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    poll.question,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${Fmt.compact(poll.voters)} votes · ${timeLeft(poll.endsAt, now)}'
                    '${poll.type == PollType.single ? '' : ' · ${poll.type.label}'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                  if (leader != null) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        minHeight: 6,
                        value: poll.shareOf(leader).clamp(0.0, 1.0),
                        color: poll.category.color,
                        backgroundColor: poll.category.color.withValues(
                          alpha: 0.14,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${poll.options[leader].label} ${isOpen ? 'leads' : 'won'} with ${Fmt.percent(poll.shareOf(leader))}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelMedium,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: Gap.sm),
            if (poll.hasVoted)
              Icon(
                Icons.how_to_vote_rounded,
                size: 20,
                color: context.colors.primary,
                semanticLabel: 'You voted',
              )
            else if (poll.saved)
              Icon(
                Icons.bookmark_rounded,
                size: 20,
                color: context.colors.primary,
                semanticLabel: 'Saved',
              ),
          ],
        ),
      ),
    );
  }
}
