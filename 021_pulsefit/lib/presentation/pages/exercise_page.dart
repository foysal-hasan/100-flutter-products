import 'package:pulsefit/core/core.dart';

import '../../domain/coach.dart';
import '../../domain/movement.dart';
import '../../domain/workout.dart';
import '../training_context.dart';
import '../widgets/muscle_style.dart';
import 'exercise_form_page.dart';
import 'workout_detail_page.dart';

/// Technique, estimated strength and full history of one exercise.
class ExercisePage extends StatelessWidget {
  const ExercisePage({super.key, required this.name});

  final String name;

  void _delete(BuildContext context, Movement movement) {
    final library = context.read<CollectionCubit<Movement>>();
    final used = context
        .read<CollectionCubit<Program>>()
        .items
        .where((p) => p.exercises.any((e) => e.name == name))
        .firstOrNull;
    if (used != null) {
      context.toast('Remove it from ${used.title} first');
      return;
    }
    context.pop();
    library.remove(movement.id);
    context.undoToast('$name deleted', () => library.add(movement));
  }

  @override
  Widget build(BuildContext context) {
    final movement = context.select(
      (CollectionCubit<Movement> c) =>
          c.items.where((m) => m.name == name).firstOrNull,
    );
    final history = exerciseHistory(context.watchLogs(), name);
    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        actions: [
          if (movement?.custom ?? false) ...[
            IconButton(
              tooltip: 'Edit exercise',
              onPressed: () => context.push<void>(
                ExerciseFormPage(movement: movement, used: history.isNotEmpty),
              ),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Delete exercise',
              onPressed: () => _delete(context, movement!),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          if (movement != null)
            Row(
              children: [
                MuscleBadge(movement.muscle, size: 56),
                const SizedBox(width: Gap.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(movement.muscle, style: context.text.titleLarge),
                      Text(
                        movement.equipment,
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          if (history.isNotEmpty) ...[
            const SizedBox(height: Gap.lg),
            _Strength(history: history),
          ],
          if (movement != null && movement.cues.isNotEmpty) ...[
            const SectionHeader('Technique'),
            for (final (i, cue) in movement.cues.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 28,
                      child: Text(
                        '${i + 1}',
                        style: context.text.titleMedium?.copyWith(
                          color: context.colors.primary,
                        ),
                      ),
                    ),
                    Expanded(child: Text(cue, style: context.text.bodyLarge)),
                  ],
                ),
              ),
          ],
          SectionHeader(
            history.isEmpty ? 'History' : 'Last ${history.length} sessions',
          ),
          if (history.isEmpty)
            Text(
              'Log this exercise in a workout to see your strength curve.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          for (final (log, sets) in history)
            ListTile(
              contentPadding: EdgeInsets.zero,
              onTap: () => context.push<void>(WorkoutDetailPage(logId: log.id)),
              title: Text(Fmt.weekday(log.date)),
              subtitle: Text(log.title),
              trailing: Text(
                setsSummary(sets, context.unit.number),
                style: context.text.titleSmall,
              ),
            ),
        ],
      ),
    );
  }
}

/// `60 × 8, 8, 7`, or only reps for bodyweight sets.
String setsSummary(List<SetLog> sets, String Function(double kg) number) {
  final reps = sets.map((s) => s.reps).join(', ');
  final top = sets.fold<double>(0, (m, s) => s.weight > m ? s.weight : m);
  return top == 0 ? '$reps reps' : '${number(top)} × $reps';
}

class _Strength extends StatelessWidget {
  const _Strength({required this.history});

  final List<(WorkoutLog, List<SetLog>)> history;

  @override
  Widget build(BuildContext context) {
    final unit = context.unit;
    final weighted = history.any((h) => h.$2.any((s) => s.weight > 0));
    double best(List<SetLog> sets) => weighted
        ? sets.fold(0, (m, s) => s.oneRepMax > m ? s.oneRepMax : m)
        : sets.fold(0, (m, s) => s.reps > m ? s.reps / 1 : m);
    final values = [for (final h in history.reversed) best(h.$2)];
    final top = values.reduce((a, b) => a > b ? a : b);
    final gain = values.last - values.first;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            weighted ? 'Estimated one-rep max' : 'Best set',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: Text(
                  weighted ? unit.format(top) : '${top.round()} reps',
                  style: context.text.headlineMedium,
                ),
              ),
              if (gain.abs() >= 0.5)
                Pill(
                  '${gain > 0 ? '+' : '-'}${weighted ? unit.format(gain.abs()) : gain.abs().round()}',
                  color: gain > 0
                      ? const Color(0xFF2FB673)
                      : context.colors.tertiary,
                ),
            ],
          ),
          if (values.length > 1) ...[
            const SizedBox(height: Gap.lg),
            LineChart(
              values: values,
              height: 120,
              labels: [
                Fmt.dayMonth(history.last.$1.date),
                Fmt.dayMonth(history.first.$1.date),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
