import 'package:nutrilog/core/core.dart';

import '../../domain/diary.dart';
import '../../domain/nutrition.dart';
import '../../domain/profile.dart';
import '../../domain/user_prefs.dart';
import '../cubits/prefs_cubit.dart';
import 'macro_style.dart';
import 'meal_card.dart';
import 'workout_sheet.dart';

/// Rings, budget, meals and exercise of one day.
class DayView extends StatelessWidget {
  const DayView({super.key, required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) => CollectionView<Targets>(
    builder: (context, _) => CollectionView<FoodEntry>(
      builder: (context, _) {
        final diary = context.watchDiary();
        final entries = diary.on(day);
        final eaten = diary.eatenOn(day);
        final target = diary.targetOn(day);
        final date = day.dateOnly.add(const Duration(hours: 12));
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            AppCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      MacroRings(
                        eaten: eaten,
                        target: target,
                        left: diary.leftOn(day),
                      ),
                      const SizedBox(width: Gap.xl),
                      Expanded(
                        child: MacroLegend(eaten: eaten, target: target),
                      ),
                    ],
                  ),
                  const SizedBox(height: Gap.lg),
                  _Budget(diary: diary, day: day),
                ],
              ),
            ),
            for (final meal in Meal.values)
              Padding(
                padding: const EdgeInsets.only(top: Gap.md),
                child: MealCard(
                  meal: meal,
                  date: date,
                  entries: entries.where((e) => e.meal == meal).toList(),
                ),
              ),
            const SizedBox(height: Gap.md),
            _Exercise(day: date, workouts: diary.workoutsOn(day)),
          ],
        );
      },
    ),
  );
}

class _Budget extends StatelessWidget {
  const _Budget({required this.diary, required this.day});

  final Diary diary;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final EnergyUnit unit = context.select((PrefsCubit c) => c.state.energy);
    final parts = [
      ('Target', '', diary.targetOn(day).calories),
      if (diary.countExercise) ('Exercise', '+', diary.burnedOn(day)),
      ('Eaten', '-', diary.eatenOn(day).calories),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: context.colors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (final (label, sign, value) in parts)
            Expanded(
              child: Column(
                children: [
                  Text(
                    '$sign ${Fmt.number(unit.from(value))}'.trim(),
                    style: context.text.titleSmall,
                  ),
                  Text(
                    label,
                    style: context.text.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Exercise extends StatelessWidget {
  const _Exercise({required this.day, required this.workouts});

  final DateTime day;
  final List<Workout> workouts;

  void _delete(BuildContext context, Workout workout) {
    final cubit = context.read<CollectionCubit<Workout>>()..remove(workout.id);
    context.undoToast('${workout.name} removed', () => cubit.add(workout));
  }

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.fromLTRB(16, 4, 4, 6),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(child: Text('Exercise', style: context.text.titleMedium)),
            IconButton(
              tooltip: 'Add exercise',
              color: context.colors.primary,
              onPressed: () =>
                  context.sheet<void>((_) => WorkoutSheet(date: day)),
              icon: const Icon(Icons.add_circle_rounded),
            ),
          ],
        ),
        for (final w in workouts)
          ListTile(
            dense: true,
            contentPadding: const EdgeInsets.only(right: 2),
            onTap: () =>
                context.sheet<void>((_) => WorkoutSheet(date: day, workout: w)),
            title: Text(w.name, style: context.text.bodyLarge),
            subtitle: Text('${w.minutes} min'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.energy(w.calories),
                  style: context.text.titleSmall,
                ),
                IconButton(
                  tooltip: 'Remove ${w.name}',
                  onPressed: () => _delete(context, w),
                  icon: const Icon(Icons.close_rounded, size: 18),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
