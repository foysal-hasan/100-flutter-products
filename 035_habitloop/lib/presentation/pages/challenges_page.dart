import 'package:habitloop/core/core.dart';

import '../../domain/challenge.dart';
import '../../domain/habit.dart';
import '../widgets/challenge_card.dart';
import '../widgets/habit_visuals.dart';
import 'badges_page.dart';
import 'challenge_form_page.dart';

class ChallengesPage extends StatelessWidget {
  const ChallengesPage({super.key});

  static const _order = [
    (ChallengeState.active, 'Running'),
    (ChallengeState.upcoming, 'Coming up'),
    (ChallengeState.won, 'Won'),
    (ChallengeState.lost, 'Ended'),
  ];

  @override
  Widget build(BuildContext context) {
    final habits = context.watch<CollectionCubit<Habit>>();
    final today = context.today;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Challenges'),
        actions: [
          IconButton(
            tooltip: 'Badges',
            onPressed: () => context.push<void>(const BadgesPage()),
            icon: const Icon(Icons.workspace_premium_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_challenge',
        onPressed: () => context.push<void>(const ChallengeFormPage()),
        icon: const Icon(Icons.flag_rounded),
        label: const Text('New challenge'),
      ),
      body: CollectionView<Challenge>(
        empty: const EmptyState(
          icon: Icons.flag_rounded,
          title: 'No challenges yet',
          message: 'Pick a habit, a number of days and a reward.',
        ),
        builder: (context, challenges) {
          final groups = <ChallengeState, List<(Challenge, Habit)>>{};
          for (final challenge in challenges) {
            final habit = habits.byId(challenge.habitId);
            if (habit == null) continue;
            final state = ChallengeStatus.of(challenge, habit, today).state;
            (groups[state] ??= []).add((challenge, habit));
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            children: [
              for (final (state, title) in _order)
                if (groups[state] case final entries?) ...[
                  SectionHeader(
                    title,
                    padding: const EdgeInsets.only(top: Gap.lg, bottom: 10),
                  ),
                  for (final (challenge, habit) in entries)
                    ChallengeCard(challenge: challenge, habit: habit),
                ],
            ],
          );
        },
      ),
    );
  }
}
