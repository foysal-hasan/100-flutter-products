import 'package:fastwindow/core/core.dart';

import '../../domain/fast.dart';
import '../../domain/schedule.dart';
import '../widgets/fast_context.dart';
import '../widgets/fields.dart';
import '../widgets/layout.dart';

/// Changes start or goal of the running fast, or discards it.
class AdjustSheet extends StatefulWidget {
  const AdjustSheet({super.key, required this.fast});

  final Fast fast;

  @override
  State<AdjustSheet> createState() => _AdjustSheetState();
}

class _AdjustSheetState extends State<AdjustSheet> {
  late DateTime _start = widget.fast.start;
  late int _hours = widget.fast.goalHours.clamp(minPlanHours, maxPlanHours);

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final problem = fastProblem(
      start: _start,
      end: null,
      fasts: context.fasts,
      now: now,
      exceptId: widget.fast.id,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Adjust this fast', style: context.text.headlineSmall),
        const SizedBox(height: 18),
        DateTimeField(
          label: 'Started',
          value: _start,
          firstDate: now.subtract(const Duration(days: 2)),
          lastDate: now,
          onChanged: (at) => setState(() => _start = at),
        ),
        if (problem != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              problem,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.error,
              ),
            ),
          ),
        FieldLabel('Goal: $_hours hours'),
        Slider(
          value: _hours.toDouble(),
          min: minPlanHours.toDouble(),
          max: maxPlanHours.toDouble(),
          divisions: maxPlanHours - minPlanHours,
          label: '$_hours h',
          onChanged: (v) => setState(() => _hours = v.round()),
        ),
        const SizedBox(height: 10),
        FilledButton(
          onPressed: problem != null
              ? null
              : () {
                  context.read<CollectionCubit<Fast>>().update(
                    widget.fast.copyWith(start: _start, goalHours: _hours),
                  );
                  context.pop<void>();
                },
          child: const Text('Save changes'),
        ),
        TextButton(
          onPressed: () => context
            ..removeWithUndo<Fast>(widget.fast, 'Fast discarded')
            ..pop<void>(),
          child: Text(
            'Discard this fast',
            style: TextStyle(color: context.colors.error),
          ),
        ),
      ],
    );
  }
}
