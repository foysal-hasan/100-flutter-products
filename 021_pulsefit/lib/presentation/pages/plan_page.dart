import 'package:pulsefit/core/core.dart';

import '../../domain/plan.dart';
import '../../domain/weekly_stats.dart';
import '../../domain/workout.dart';
import '../training_context.dart';
import '../widgets/plan_day_card.dart';

class PlanPage extends StatelessWidget {
  const PlanPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Weekly plan')),
    body: CollectionView<Program>(
      builder: (context, programs) {
        final plan = context.watch<CollectionCubit<PlanDay>>().items;
        final week = planWeek(plan, context.watchLogs(), DateTime.now());
        final goal = context.weeklyGoal;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            _PlanSummary(plan: plan, programs: programs, goal: goal),
            const SizedBox(height: Gap.lg),
            for (final day in week)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PlanDayCard(
                  day: day,
                  program: programs
                      .where((p) => p.id == day.plan?.programId)
                      .firstOrNull,
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _PlanSummary extends StatelessWidget {
  const _PlanSummary({
    required this.plan,
    required this.programs,
    required this.goal,
  });

  final List<PlanDay> plan;
  final List<Program> programs;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final planned = [
      for (final day in plan) ...programs.where((p) => p.id == day.programId),
    ];
    final minutes = planned.fold<int>(0, (s, p) => s + p.estimatedMinutes);
    final sets = <String, int>{};
    for (final e in planned.expand((p) => p.exercises)) {
      sets[e.muscle] = (sets[e.muscle] ?? 0) + e.sets;
    }
    final missing = const [
      'Chest',
      'Back',
      'Shoulders',
      'Legs',
      'Core',
    ].where((m) => (sets[m] ?? 0) < MuscleLoad.minSets / 2).toList();
    final note = plan.length < goal
        ? 'Your goal is $goal workouts. Add ${goal - plan.length} more to match it.'
        : missing.isEmpty
        ? 'Every major muscle group is covered.'
        : '${missing.join(' and ')} barely covered. Swap in a program for it.';
    final good = plan.length >= goal && missing.isEmpty;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${plan.length} sessions, about $minutes min',
            style: context.text.titleLarge,
          ),
          const SizedBox(height: Gap.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Gap.sm,
            children: [
              Icon(
                good
                    ? Icons.check_circle_rounded
                    : Icons.tips_and_updates_rounded,
                size: 18,
                color: good ? const Color(0xFF2FB673) : context.colors.tertiary,
              ),
              Expanded(
                child: Text(
                  note,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
