import 'package:habitloop/core/core.dart';

import '../../domain/challenge.dart';
import '../../domain/habit.dart';
import '../../domain/insights.dart';
import '../widgets/habit_visuals.dart';

class BadgesPage extends StatelessWidget {
  const BadgesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final today = context.today;
    final habits = context.watch<CollectionCubit<Habit>>();
    final won = context.watch<CollectionCubit<Challenge>>().state.items.where((
      c,
    ) {
      final habit = habits.byId(c.habitId);
      return habit != null &&
          ChallengeStatus.of(c, habit, today).state == ChallengeState.won;
    }).length;
    final all = awards(
      activeHabits(habits.items),
      context.watch<CollectionCubit<CheckIn>>().state.items,
      today,
      context.pauses,
      won,
    );
    final earned = all.where((b) => b.isEarned).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Badges')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(
            '$earned of ${all.length} earned',
            style: context.text.headlineSmall,
          ),
          const SizedBox(height: Gap.lg),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisExtent: 178,
              mainAxisSpacing: Gap.md,
              crossAxisSpacing: Gap.md,
            ),
            itemCount: all.length,
            itemBuilder: (_, i) => _BadgeCard(badge: all[i]),
          ),
        ],
      ),
    );
  }
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({required this.badge});

  final Award badge;

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFEAB308);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ProgressRing(
            value: badge.progress,
            size: 60,
            thickness: 6,
            color: badge.isEarned ? gold : context.colors.primary,
            child: Icon(
              badge.isEarned
                  ? Icons.workspace_premium_rounded
                  : Icons.lock_outline_rounded,
              color: badge.isEarned ? gold : context.muted,
            ),
          ),
          const SizedBox(height: Gap.md),
          Text(
            badge.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleSmall,
          ),
          Text(
            badge.isEarned
                ? badge.description
                : '${badge.description}\n${Fmt.number(badge.current)} of ${Fmt.number(badge.target)}',
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall?.copyWith(color: context.muted),
          ),
        ],
      ),
    );
  }
}
