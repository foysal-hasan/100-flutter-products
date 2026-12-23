import 'package:lingoleap/core/core.dart';

import '../../domain/learner.dart';
import '../../domain/session.dart';
import '../../domain/word.dart';
import '../cubits/prefs_cubit.dart';
import '../study_context.dart';
import '../widgets/medal_tile.dart';
import '../widgets/session_tile.dart';
import 'history_page.dart';
import 'medals_page.dart';
import 'study_settings_page.dart';
import 'streak_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final learner = context.watchLearner;
    final user = context.watch<AccountCubit>().state.user;
    final log = context.watchAll<SessionRecord>();
    final medals = context.watchMedals;
    final memories = context.watchAll<WordMemory>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const StudySettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: learner == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                Row(
                  spacing: 14,
                  children: [
                    Avatar(user?.name ?? 'You', size: 64),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? 'You',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleLarge,
                          ),
                          Text(
                            'Learning Spanish from English',
                            style: context.text.bodyMedium?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _Stats(learner: learner, memories: memories),
                const SectionHeader('This week'),
                _WeekCard(learner: learner),
                SectionHeader(
                  'Medals',
                  actionLabel: 'See all',
                  onAction: () => context.push<void>(const MedalsPage()),
                ),
                Row(
                  spacing: 10,
                  children: [
                    for (final medal in medals.take(3))
                      Expanded(child: MedalBadge(progress: medal)),
                  ],
                ),
                SectionHeader(
                  'Recent sessions',
                  actionLabel: 'History',
                  onAction: () => context.push<void>(const HistoryPage()),
                ),
                if (log.isEmpty)
                  Text(
                    'Finished sessions will be listed here.',
                    style: context.text.bodyMedium,
                  )
                else
                  Card(
                    child: Column(
                      children: [
                        for (final record in log.take(3))
                          SessionTile(record: record),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.learner, required this.memories});

  final Learner learner;
  final List<WordMemory> memories;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 10,
    children: [
      Expanded(
        child: GestureDetector(
          onTap: () => context.push<void>(const StreakPage()),
          child: StatTile(
            label: 'Day streak',
            value: '${learner.streakAt(DateTime.now())}',
            icon: Icons.local_fire_department_rounded,
            color: context.colors.tertiary,
          ),
        ),
      ),
      Expanded(
        child: StatTile(
          label: 'Total XP',
          value: Fmt.number(learner.totalXp),
          icon: Icons.bolt_rounded,
        ),
      ),
      Expanded(
        child: StatTile(
          label: 'Words',
          value: '${memories.where((m) => m.stage > 0).length}',
          icon: Icons.translate_rounded,
          color: const Color(0xFF9A6BFF),
        ),
      ),
    ],
  );
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.learner});

  final Learner learner;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final goal = context.watch<PrefsCubit>().state.dailyGoal;
    final days = [for (var i = 6; i >= 0; i--) dayBefore(now, i)];
    final reached = days.where((d) => learner.xpOn(d) >= goal).length;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Goal of $goal XP reached on $reached of 7 days',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          BarChart(
            height: 140,
            format: (v) => '${v.round()}',
            points: [
              for (final day in days)
                ChartPoint(
                  Fmt.pattern('E', day),
                  learner.xpOn(day).toDouble(),
                  color: learner.xpOn(day) >= goal
                      ? context.colors.primary
                      : Color.lerp(
                          context.colors.primary,
                          context.colors.surfaceContainerLow,
                          0.6,
                        ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
