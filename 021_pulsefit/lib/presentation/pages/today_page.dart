import 'package:pulsefit/core/core.dart';

import '../../domain/plan.dart';
import '../../domain/weekly_stats.dart';
import '../../domain/workout.dart';
import '../cubits/prefs_cubit.dart';
import '../training_context.dart';
import '../widgets/today_hero.dart';
import '../widgets/week_strip.dart';
import '../widgets/workout_tile.dart';
import 'history_page.dart';
import 'inbox_page.dart';
import 'muscle_balance_page.dart';
import 'preferences_page.dart';
import 'session_page.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) {
    final name = context.select((AccountCubit c) => c.state.user?.name) ?? '';
    final seen = context.select(
      (PrefsCubit c) => c.state.unreadSince(DateTime.now().dateOnly),
    );
    final unread = context
        .watchInbox()
        .where((n) => n.date.isAfter(seen))
        .length;
    return Scaffold(
      appBar: AppBar(
        title: Text('Hi, ${name.split(' ').first}'),
        actions: [
          IconButton(
            tooltip: 'Inbox',
            onPressed: () => context.push<void>(const InboxPage()),
            icon: Badge.count(
              count: unread,
              isLabelVisible: unread > 0,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const PreferencesPage()),
            icon: Avatar(name, size: 32),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: CollectionView<Program>(
        empty: const EmptyState(
          icon: Icons.fitness_center_rounded,
          title: 'No programs yet',
        ),
        builder: (context, programs) => CollectionView<WorkoutLog>(
          builder: (context, _) => const _Dashboard(),
        ),
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final logs = context.watchLogs();
    final week = planWeek(
      context.watch<CollectionCubit<PlanDay>>().items,
      logs,
      now,
    );
    final goal = context.weeklyGoal;
    final stats = WeeklyStats(logs, now);
    final draft = context.watch<DraftCubit>().state;
    final sets = weeklyMuscleSets(logs, context.watchMuscles(), now);
    final streak = goalStreak(logs, now, goal);
    final today = week.firstWhere((d) => d.date.isSameDay(now)).plan;
    final trainedToday = {
      ...?context
          .watch<CollectionCubit<Program>>()
          .byId(today?.programId ?? '')
          ?.exercises
          .map((e) => e.muscle),
    };
    for (final muscle in trainedToday) {
      sets.remove(muscle);
    }
    final weakest = sets.isEmpty
        ? null
        : sets.entries.reduce((a, b) => b.value < a.value ? b : a);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        if (draft != null) ...[
          AppCard(
            color: context.colors.tertiary,
            onTap: () => context.push<void>(
              SessionPage(program: draft.program, draft: draft),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.play_circle_fill_rounded,
                  size: 32,
                  color: context.colors.onTertiary,
                ),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Resume ${draft.program.title}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleMedium?.copyWith(
                          color: context.colors.onTertiary,
                        ),
                      ),
                      Text(
                        '${draft.sets.length} sets logged · saved ${Fmt.ago(draft.savedAt)}',
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.md),
        ],
        TodayHero(week: week),
        SectionHeader(
          'This week',
          actionLabel: 'Edit plan',
          onAction: () => AppShell.goTo(context, 1),
        ),
        AppCard(
          child: Column(
            children: [
              WeekStrip(week: week),
              const SizedBox(height: Gap.lg),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      stats.workouts >= goal
                          ? 'Weekly goal reached'
                          : '${goal - stats.workouts} to go this week',
                      style: context.text.titleSmall,
                    ),
                  ),
                  Text(
                    '${stats.workouts} of $goal',
                    style: context.text.titleSmall?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Gap.sm),
              LinearProgressIndicator(
                value: (stats.workouts / goal).clamp(0, 1),
                minHeight: 7,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        ),
        const SizedBox(height: Gap.md),
        Row(
          spacing: Gap.md,
          children: [
            Expanded(
              child: StatTile(
                icon: Icons.local_fire_department_rounded,
                color: context.colors.tertiary,
                value: streak == 1 ? '1 week' : '$streak weeks',
                label: 'Goal streak',
              ),
            ),
            Expanded(
              child: StatTile(
                icon: Icons.monitor_weight_outlined,
                value: context.unit.volume(stats.volume),
                label: 'Lifted this week',
              ),
            ),
          ],
        ),
        if (logs.isNotEmpty &&
            weakest != null &&
            weakest.value < MuscleLoad.minSets) ...[
          const SizedBox(height: Gap.md),
          _FocusCard(muscle: weakest.key, sets: weakest.value),
        ],
        SectionHeader(
          'Recent sessions',
          actionLabel: 'See all',
          onAction: () => context.push<void>(const HistoryPage()),
        ),
        if (logs.isEmpty)
          Text(
            'Your finished workouts will appear here.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        for (final log in logs.take(4)) WorkoutTile(log),
      ],
    );
  }
}

class _FocusCard extends StatelessWidget {
  const _FocusCard({required this.muscle, required this.sets});

  final String muscle;
  final double sets;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: () => context.push<void>(const MuscleBalancePage()),
    child: Row(
      children: [
        Icon(Icons.tips_and_updates_rounded, color: context.colors.tertiary),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$muscle needs work', style: context.text.titleMedium),
              Text(
                sets == 0
                    ? 'No sets in the last 7 days'
                    : 'Only ${Fmt.number(sets)} sets in the last 7 days',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded),
      ],
    ),
  );
}
