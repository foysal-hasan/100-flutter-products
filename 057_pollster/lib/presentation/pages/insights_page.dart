import 'package:pollster/core/core.dart';

import '../../domain/insights.dart';
import '../../domain/people.dart';
import '../../domain/poll.dart';
import '../../domain/tally.dart';
import '../poll_scope.dart';
import '../widgets/poll_row.dart';
import '../widgets/streak_strip.dart';
import 'settings_page.dart';

/// The user's voting personality.
class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select((AccountCubit c) => c.state.user);
    if (user == null) return const Scaffold();
    return Scaffold(
      appBar: AppBar(
        title: const Text('You'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const PollSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: CollectionView<Poll>(
        builder: (context, _) {
          final now = DateTime.now();
          final view = context.watchPolls();
          final profile = voterProfile(view.polls, now, user.id);
          final reach = view.myPolls.fold(0, (sum, p) => sum + p.otherVoters);
          final categories = profile.byCategory.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              Row(
                children: [
                  Avatar(user.name, size: 60),
                  const SizedBox(width: Gap.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.headlineSmall,
                        ),
                        Text(
                          '@${handleFor(user.name)} · ${view.myPolls.length} polls asked',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Gap.lg),
              _CrowdCard(profile),
              const SizedBox(height: Gap.md),
              StreakStrip(
                streak: profile.streak,
                days: profile.votedDays,
                today: now,
              ),
              const SizedBox(height: Gap.md),
              Row(
                spacing: Gap.sm,
                children: [
                  Expanded(
                    child: StatTile(label: 'Votes', value: '${profile.votes}'),
                  ),
                  Expanded(
                    child: StatTile(
                      label: 'Points',
                      value: Fmt.number(profile.points),
                    ),
                  ),
                  Expanded(
                    child: StatTile(
                      label: 'Reached',
                      value: Fmt.compact(reach),
                    ),
                  ),
                ],
              ),
              if (categories.isNotEmpty) ...[
                const SectionHeader('What you vote on'),
                AppCard(
                  child: Row(
                    children: [
                      DonutChart(
                        size: 116,
                        thickness: 18,
                        points: [
                          for (final e in categories)
                            ChartPoint(
                              e.key.label,
                              e.value.toDouble(),
                              color: e.key.color,
                            ),
                        ],
                        center: Text(
                          '${profile.votes}',
                          style: context.text.headlineSmall,
                        ),
                      ),
                      const SizedBox(width: Gap.xl),
                      Expanded(
                        child: Column(
                          spacing: 6,
                          children: [
                            for (final e in categories)
                              Row(
                                children: [
                                  Icon(
                                    e.key.icon,
                                    size: 16,
                                    color: e.key.color,
                                  ),
                                  const SizedBox(width: Gap.sm),
                                  Expanded(child: Text(e.key.label)),
                                  Text(
                                    '${e.value}',
                                    style: context.text.titleSmall,
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (profile.boldest case final poll?) ...[
                const SectionHeader('Your boldest vote'),
                Text(
                  'Only ${Fmt.percent(poll.shareOf(poll.myPicks.first))} chose "${poll.options[poll.myPicks.first].label}" with you.',
                  style: context.text.bodyMedium,
                ),
                const SizedBox(height: Gap.md),
                PollRow(poll: poll),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Headline card: how often the user lands on the winning side.
class _CrowdCard extends StatelessWidget {
  const _CrowdCard(this.profile);

  final VoterProfile profile;

  @override
  Widget build(BuildContext context) {
    const ink = Colors.white;
    return ArtTile(
      color: const Color(0xFF0E7490),
      seed: 5,
      radius: 24,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            ProgressRing(
              value: profile.agreement,
              size: 92,
              thickness: 10,
              color: const Color(0xFFFACC15),
              child: Text(
                Fmt.percent(profile.agreement),
                style: context.text.titleLarge?.copyWith(color: ink),
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.title,
                    style: context.text.titleLarge?.copyWith(color: ink),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'You side with the majority ${profile.withMajority} times out of ${profile.decided}.',
                    style: context.text.bodyMedium?.copyWith(color: ink),
                  ),
                  const SizedBox(height: Gap.sm),
                  Text(
                    profile.settledGuesses == 0
                        ? 'No settled guesses yet'
                        : '${profile.rightGuesses} of ${profile.settledGuesses} crowd guesses right',
                    style: context.text.labelLarge?.copyWith(
                      color: const Color(0xFFFDE68A),
                    ),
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
