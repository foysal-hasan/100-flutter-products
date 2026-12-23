import 'package:habitloop/core/core.dart';

import '../../domain/challenge.dart';
import '../../domain/habit.dart';
import '../../domain/streaks.dart';
import '../../domain/strength.dart';
import '../widgets/challenge_card.dart';
import '../widgets/habit_calendar.dart';
import '../widgets/habit_visuals.dart';
import '../widgets/heatmap.dart';
import '../widgets/log_sheet.dart';
import 'challenge_form_page.dart';
import 'habit_form_page.dart';

enum _Action { archive, delete }

class HabitPage extends StatelessWidget {
  const HabitPage({super.key, required this.habitId});

  final String habitId;

  void _archive(BuildContext context, Habit habit) {
    final cubit = context.read<CollectionCubit<Habit>>()
      ..update(habit.copyWith(archived: !habit.archived));
    context.undoToast(
      habit.archived ? 'Habit restored' : 'Habit archived, history kept',
      () => cubit.update(habit),
    );
  }

  Future<void> _delete(BuildContext context, Habit habit) async {
    final habits = context.read<CollectionCubit<Habit>>();
    final challenges = context.read<CollectionCubit<Challenge>>();
    final linked = challenges.items
        .where((c) => c.habitId == habit.id)
        .toList();
    context
      ..undoToast('Habit deleted', () async {
        await habits.add(habit);
        for (final challenge in linked) {
          await challenges.add(challenge);
        }
      })
      ..pop<void>();
    for (final challenge in linked) {
      await challenges.remove(challenge.id);
    }
    await habits.remove(habit.id);
  }

  @override
  Widget build(BuildContext context) {
    final habit = context.watch<CollectionCubit<Habit>>().byId(habitId);
    if (habit == null) return const Scaffold();
    final today = context.today;
    final pauses = context.pauses;
    final color = Color(habit.color);
    final challenges = context
        .watch<CollectionCubit<Challenge>>()
        .state
        .items
        .where((c) => c.habitId == habitId);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit habit',
            onPressed: () => context.push<void>(HabitFormPage(habit: habit)),
            icon: const Icon(Icons.edit_outlined),
          ),
          PopupMenuButton<_Action>(
            tooltip: 'Habit menu',
            onSelected: (action) => switch (action) {
              _Action.archive => _archive(context, habit),
              _Action.delete => _delete(context, habit),
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _Action.archive,
                child: Text(habit.archived ? 'Restore' : 'Archive'),
              ),
              const PopupMenuItem(value: _Action.delete, child: Text('Delete')),
            ],
          ),
        ],
      ),
      bottomNavigationBar: habit.archived
          ? null
          : SafeArea(
              minimum: const EdgeInsets.all(Gap.lg),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => showLogSheet(context, habit, today),
                child: Text(
                  habit.kind == HabitKind.check
                      ? (habit.isDone(today)
                            ? 'Done today, change'
                            : 'Log today')
                      : 'Log today: ${habit.amountOn(today)} of ${habit.describe(habit.target)}',
                ),
              ),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            children: [
              HabitBadge(habit: habit, size: 64),
              const SizedBox(width: Gap.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(habit.name, style: context.text.headlineSmall),
                    Text(
                      [
                        habit.schedule.label,
                        if (habit.cue.isNotEmpty) habit.cue,
                      ].join('\n'),
                      style: context.text.bodyMedium?.copyWith(
                        color: context.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          Row(
            spacing: Gap.md,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Streak',
                  value: currentStreak(habit, today, pauses).label,
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Best',
                  value: bestStreak(habit, today, pauses).label,
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Since',
                  value: Fmt.dayMonth(habit.createdAt),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.md),
          _StrengthCard(
            habit: habit,
            series: strengthSeries(habit, today, pauses),
          ),
          const SizedBox(height: Gap.md),
          HabitCalendar(habit: habit, today: today),
          if (challenges.isNotEmpty || !habit.archived)
            SectionHeader(
              'Challenges',
              actionLabel: habit.archived ? null : 'Start one',
              onAction: () =>
                  context.push<void>(ChallengeFormPage(habitId: habit.id)),
            ),
          if (challenges.isEmpty)
            Text(
              'Give this habit a finish line and a reward.',
              style: context.text.bodyMedium?.copyWith(color: context.muted),
            ),
          for (final challenge in challenges)
            ChallengeCard(challenge: challenge, habit: habit),
          const SectionHeader('Last 16 weeks'),
          AppCard(
            child: Heatmap(
              color: color,
              today: today,
              valueOf: (day) => switch (habit.statusOn(day, today, pauses)) {
                DayStatus.notDue || DayStatus.skipped => null,
                _ => habit.progressOn(day),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StrengthCard extends StatelessWidget {
  const _StrengthCard({required this.habit, required this.series});

  final Habit habit;

  /// Daily strength, oldest first.
  final List<double> series;

  String get _verdict => switch (series.lastOrNull ?? 0) {
    >= 0.85 => 'Second nature',
    >= 0.6 => 'Well established',
    >= 0.3 => 'Taking root',
    _ => 'Just started',
  };

  @override
  Widget build(BuildContext context) {
    final color = context.readable(Color(habit.color));
    final now = series.lastOrNull ?? 0;
    final before = series.length > 30 ? series[series.length - 31] : null;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Fmt.percent(now),
                style: context.text.headlineLarge?.copyWith(color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Text(_verdict, style: context.text.titleMedium),
                ),
              ),
              if (before != null)
                Pill(
                  '${now >= before ? '+' : ''}${((now - before) * 100).round()} in 30 days',
                  color: now >= before
                      ? context.colors.primary
                      : context.colors.error,
                ),
            ],
          ),
          if (series.length > 1) ...[
            const SizedBox(height: Gap.md),
            LineChart(
              values: series,
              height: 84,
              color: color,
              labels: [series.length < 90 ? 'Start' : '90 days ago', 'Today'],
            ),
          ],
          const SizedBox(height: Gap.sm),
          Text(
            'Strength grows with every success and forgives a single miss.',
            style: context.text.bodySmall?.copyWith(color: context.muted),
          ),
        ],
      ),
    );
  }
}
