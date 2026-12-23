import 'package:pollster/core/core.dart';

import '../../domain/ballot.dart';
import '../../domain/poll.dart';
import '../../domain/tally.dart';
import '../cubits/settings_cubit.dart';
import '../pages/poll_page.dart';
import '../poll_actions.dart';
import '../poll_scope.dart';
import 'ballot_box.dart';
import 'crowd_guess.dart';

/// One poll of the spotlight deck.
class SpotlightCard extends StatelessWidget {
  const SpotlightCard({
    super.key,
    required this.poll,
    required this.author,
    required this.onVoted,
  });

  final Poll poll;
  final String author;
  final VoidCallback onVoted;

  @override
  Widget build(BuildContext context) {
    final showGuess = context.select((SettingsCubit c) => c.state.remindGuess);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Card(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _CardHeader(poll: poll, author: author),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                children: [
                  BallotBox(poll: poll, onVoted: onVoted),
                  _Standing(poll: poll),
                  if (showGuess) ...[
                    const SizedBox(height: Gap.sm),
                    SizedBox(
                      width: double.infinity,
                      child: CrowdGuess(poll: poll),
                    ),
                  ],
                  const SizedBox(height: Gap.sm),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${Fmt.number(poll.voters)} votes · ${timeLeft(poll.endsAt, DateTime.now())}',
                          style: context.text.bodySmall,
                        ),
                      ),
                      IconButton(
                        tooltip: poll.saved ? 'Remove from saved' : 'Save',
                        onPressed: () => context.toggleSaved(poll),
                        icon: Icon(
                          poll.saved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          size: 20,
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            context.push<void>(PollPage(pollId: poll.id)),
                        child: const Text('Details'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tells voters how much company they have.
class _Standing extends StatelessWidget {
  const _Standing({required this.poll});

  final Poll poll;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    if (!poll.hasVoted || !resultsVisible(poll, now, context.meId)) {
      return const SizedBox.shrink();
    }
    final pick = poll.myPicks.first;
    final others = poll.votesFor(pick) - 1;
    final isLeading = poll.leader == pick;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: Gap.sm),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            isLeading ? Icons.groups_rounded : Icons.diversity_2_rounded,
            color: context.colors.primary,
          ),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Text(
              others == 0
                  ? 'You are the first to say ${poll.options[pick].label}.'
                  : '${Fmt.number(others)} people agree with you. '
                        '${isLeading ? 'You are on the winning side.' : 'The majority sees it differently.'}',
              style: context.text.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _CardHeader extends StatelessWidget {
  const _CardHeader({required this.poll, required this.author});

  final Poll poll;
  final String author;

  @override
  Widget build(BuildContext context) => ArtTile(
    color: poll.category.color,
    seed: poll.id.hashCode % 97,
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 150),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(poll.category.icon, color: Colors.white, size: 22),
                const SizedBox(width: Gap.sm),
                Expanded(
                  child: Text(
                    '${poll.category.label} · $author',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.labelLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Text(
              poll.question,
              style: context.text.headlineMedium?.copyWith(
                color: Colors.white,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
