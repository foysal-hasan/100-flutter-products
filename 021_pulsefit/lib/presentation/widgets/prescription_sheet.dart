import 'package:pulsefit/core/core.dart';

import '../../domain/workout.dart';
import '../training_context.dart';
import 'adjuster.dart';

/// Edits sets, reps, load and rest of one program exercise.
class PrescriptionSheet extends StatefulWidget {
  const PrescriptionSheet({super.key, required this.exercise});

  final Exercise exercise;

  @override
  State<PrescriptionSheet> createState() => _PrescriptionSheetState();
}

class _PrescriptionSheetState extends State<PrescriptionSheet> {
  late Exercise _value = widget.exercise;

  void _set(Exercise value) => setState(() => _value = value);

  @override
  Widget build(BuildContext context) {
    final unit = context.unit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(_value.name, style: context.text.titleLarge),
        const SizedBox(height: Gap.md),
        Adjuster(
          label: 'Sets',
          value: '${_value.sets}',
          onChanged: (d) =>
              _set(_value.copyWith(sets: (_value.sets + d).clamp(1, 10))),
        ),
        Adjuster(
          label: 'Reps',
          value: '${_value.reps}',
          onChanged: (d) =>
              _set(_value.copyWith(reps: (_value.reps + d).clamp(1, 50))),
        ),
        Adjuster(
          label: 'Load',
          value: unit.load(_value.weight),
          onChanged: (d) =>
              _set(_value.copyWith(weight: unit.nudge(_value.weight, d))),
        ),
        Adjuster(
          label: 'Rest',
          value: Fmt.clock(Duration(seconds: _value.restSeconds)),
          onChanged: (d) => _set(
            _value.copyWith(
              restSeconds: (_value.restSeconds + d * 15).clamp(0, 300),
            ),
          ),
        ),
        const SizedBox(height: Gap.lg),
        FilledButton(
          onPressed: () => context.pop(_value),
          child: const Text('Done'),
        ),
      ],
    );
  }
}
