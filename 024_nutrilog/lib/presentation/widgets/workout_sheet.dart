import 'package:nutrilog/core/core.dart';

import '../../domain/profile.dart';
import '../cubits/prefs_cubit.dart';

/// Adds or edits exercise with an estimate from body weight.
class WorkoutSheet extends StatefulWidget {
  const WorkoutSheet({super.key, required this.date, this.workout});

  final DateTime date;
  final Workout? workout;

  @override
  State<WorkoutSheet> createState() => _WorkoutSheetState();
}

class _WorkoutSheetState extends State<WorkoutSheet> {
  late String _kind = widget.workout?.name ?? Workout.kinds.keys.first;
  late double _minutes = (widget.workout?.minutes ?? 30).toDouble();

  @override
  Widget build(BuildContext context) {
    final weight = context.select((PrefsCubit c) => c.state.profile.weightKg);
    final calories = Workout.estimate(_kind, _minutes.round(), weight);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.workout == null ? 'Add exercise' : 'Edit exercise',
          style: context.text.titleLarge,
        ),
        const SizedBox(height: Gap.lg),
        Wrap(
          spacing: Gap.sm,
          runSpacing: Gap.sm,
          children: [
            for (final kind in Workout.kinds.keys)
              ChoiceChip(
                label: Text(
                  kind,
                  style: TextStyle(
                    color: kind == _kind
                        ? context.colors.onPrimary
                        : context.colors.onSurface,
                  ),
                ),
                selected: kind == _kind,
                onSelected: (_) => setState(() => _kind = kind),
              ),
          ],
        ),
        const SizedBox(height: Gap.xl),
        Text(
          '${_minutes.round()} minutes, about ${context.energy(calories)}',
          textAlign: TextAlign.center,
          style: context.text.titleMedium,
        ),
        Slider(
          value: _minutes,
          min: 5,
          max: 180,
          divisions: 35,
          onChanged: (v) => setState(() => _minutes = v),
        ),
        const SizedBox(height: Gap.md),
        FilledButton(
          onPressed: () {
            final cubit = context.read<CollectionCubit<Workout>>();
            final value = Workout(
              id: widget.workout?.id ?? newId(),
              name: _kind,
              minutes: _minutes.round(),
              calories: calories,
              date: widget.workout?.date ?? widget.date,
            );
            widget.workout == null ? cubit.add(value) : cubit.update(value);
            context.pop<void>();
          },
          child: const Text('Save exercise'),
        ),
      ],
    );
  }
}
