import 'package:pulsefit/core/core.dart';

import '../../domain/coach.dart';
import '../../domain/units.dart';
import '../../domain/workout.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/session_cubit.dart';
import '../pages/exercise_page.dart';
import 'adjuster.dart';
import 'plate_sheet.dart';

/// Weight and rep entry, prefilled from the previous set or the coach.
class SetLogger extends StatefulWidget {
  const SetLogger({super.key, required this.exercise});

  final Exercise exercise;

  @override
  State<SetLogger> createState() => _SetLoggerState();
}

class _SetLoggerState extends State<SetLogger> {
  late final LoadAdvice _advice;
  late final List<SetLog>? _last;
  late double _weight;
  late int _reps;
  bool _warmUp = false;

  WeightUnit get _unit => context.read<PrefsCubit>().state.unit;

  @override
  void initState() {
    super.initState();
    final logs = context.read<CollectionCubit<WorkoutLog>>().items;
    _advice = adviseLoad(widget.exercise, logs);
    _last = exerciseHistory(logs, widget.exercise.name).firstOrNull?.$2;
    final previous = context
        .read<SessionCubit>()
        .state
        .sets
        .where((s) => s.exercise == widget.exercise.name && !s.warmUp)
        .lastOrNull;
    _weight = previous?.weight ?? _advice.weight;
    _reps = widget.exercise.reps;
  }

  void _toggleWarmUp(bool warmUp) => setState(() {
    _warmUp = warmUp;
    _weight = warmUp ? _unit.nudge(_advice.weight * 0.5, -1) : _advice.weight;
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SessionCubit>();
    final done = cubit.state.completed(widget.exercise.name);
    final target = cubit.target(widget.exercise);
    if (done >= target) {
      return OutlinedButton.icon(
        onPressed: cubit.addSet,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Exercise complete. Add another set'),
      );
    }
    final tone = _advice.change > 0
        ? const Color(0xFF2FB673)
        : _advice.change < 0
        ? context.colors.tertiary
        : context.colors.onSurfaceVariant;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _warmUp ? 'Warm-up set' : 'Set ${done + 1} of $target',
                  style: context.text.titleMedium,
                ),
              ),
              if (_advice.weight > 0)
                FilterChip(
                  label: const Text('Warm-up'),
                  selected: _warmUp,
                  onSelected: _toggleWarmUp,
                  selectedColor: context.colors.tertiary.withValues(
                    alpha: 0.25,
                  ),
                ),
            ],
          ),
          const SizedBox(height: Gap.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Gap.sm,
            children: [
              Icon(
                _advice.change > 0
                    ? Icons.trending_up_rounded
                    : _advice.change < 0
                    ? Icons.trending_down_rounded
                    : Icons.trending_flat_rounded,
                size: 18,
                color: tone,
              ),
              Expanded(
                child: Text(
                  '${_advice.reason}'
                  '${_last == null ? '' : '\nLast time ${setsSummary(_last, _unit.number)}'}',
                  style: context.text.bodySmall?.copyWith(color: tone),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.sm),
          Adjuster(
            label: 'Weight',
            value: _unit.load(_weight),
            onChanged: (d) => setState(() => _weight = _unit.nudge(_weight, d)),
          ),
          Adjuster(
            label: 'Reps',
            value: '$_reps',
            onChanged: (d) => setState(() => _reps = (_reps + d).clamp(1, 100)),
          ),
          const SizedBox(height: Gap.md),
          Row(
            spacing: Gap.sm,
            children: [
              if (_weight >= 20)
                IconButton.outlined(
                  tooltip: 'Plate calculator',
                  constraints: const BoxConstraints.tightFor(
                    width: 50,
                    height: 50,
                  ),
                  onPressed: () => context.sheet<void>(
                    (_) => PlateSheet(weight: _weight, unit: _unit),
                  ),
                  icon: const Icon(Icons.album_outlined),
                ),
              Expanded(
                child: FilledButton(
                  onPressed: () => cubit.logSet(
                    weight: _weight,
                    reps: _reps,
                    warmUp: _warmUp,
                  ),
                  child: Text(_warmUp ? 'Log warm-up' : 'Log set'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
