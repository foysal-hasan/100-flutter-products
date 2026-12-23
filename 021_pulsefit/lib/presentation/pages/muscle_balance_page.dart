import 'package:pulsefit/core/core.dart';

import '../../domain/weekly_stats.dart';
import '../../domain/workout.dart';
import '../training_context.dart';
import '../widgets/body_map.dart';
import '../widgets/program_card.dart';

/// Working sets per muscle over the last seven days.
class MuscleBalancePage extends StatelessWidget {
  const MuscleBalancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final sets = weeklyMuscleSets(
      context.watchLogs(),
      context.watchMuscles(),
      DateTime.now(),
    );
    final ordered = sets.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final weak = {
      for (final e in ordered)
        if (MuscleLoad.of(e.value) == MuscleLoad.low) e.key,
    };
    int covers(Program p) => p.exercises
        .where((e) => weak.contains(e.muscle))
        .fold(0, (s, e) => s + e.sets);
    final suggested =
        context
            .watch<CollectionCubit<Program>>()
            .items
            .where((p) => covers(p) > 0)
            .toList()
          ..sort((a, b) => covers(b).compareTo(covers(a)));
    return Scaffold(
      appBar: AppBar(title: const Text('Muscle balance')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Center(
            child: BodyMap(
              height: 250,
              levels: {
                for (final e in sets.entries)
                  e.key: (e.value / MuscleLoad.minSets / 2).clamp(0, 1),
              },
            ),
          ),
          const SizedBox(height: Gap.md),
          Text(
            'Working sets in the last 7 days. Aim for '
            '${MuscleLoad.minSets} to ${MuscleLoad.maxSets} per muscle.',
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          AppCard(
            child: Column(
              spacing: 14,
              children: [for (final e in ordered) _MuscleRow(e.key, e.value)],
            ),
          ),
          if (suggested.isNotEmpty) ...[
            const SectionHeader('Fill the gaps'),
            for (final program in suggested.take(2))
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.md),
                child: ProgramCard(program),
              ),
          ],
        ],
      ),
    );
  }
}

class _MuscleRow extends StatelessWidget {
  const _MuscleRow(this.muscle, this.sets);

  final String muscle;
  final double sets;

  @override
  Widget build(BuildContext context) {
    final load = MuscleLoad.of(sets);
    final tone = switch (load) {
      MuscleLoad.low => context.colors.tertiary,
      MuscleLoad.good => const Color(0xFF2FB673),
      MuscleLoad.high => context.colors.error,
    };
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: Text(muscle, style: context.text.titleSmall)),
            Text(
              load.label,
              style: context.text.labelMedium?.copyWith(color: tone),
            ),
            SizedBox(
              width: 44,
              child: Text(
                Fmt.number(sets, decimals: sets % 1 == 0 ? 0 : 1),
                textAlign: TextAlign.end,
                style: context.text.titleSmall,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: (sets / MuscleLoad.maxSets).clamp(0, 1),
          minHeight: 7,
          color: tone,
          backgroundColor: context.colors.outlineVariant,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }
}
