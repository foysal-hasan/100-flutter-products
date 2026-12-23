import 'package:fastwindow/core/core.dart';

import '../../domain/fast.dart';
import '../../domain/schedule.dart';
import '../widgets/fast_context.dart';
import '../widgets/fields.dart';

/// Starts a fast with another length or an earlier start.
class StartSheet extends StatefulWidget {
  const StartSheet({super.key, required this.hours});

  final int hours;

  @override
  State<StartSheet> createState() => _StartSheetState();
}

class _StartSheetState extends State<StartSheet> {
  late int _hours = widget.hours;
  DateTime _start = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final problem = fastProblem(
      start: _start,
      end: null,
      fasts: context.fasts,
      now: now,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Start a fast', style: context.text.headlineSmall),
        const SizedBox(height: 18),
        DateTimeField(
          label: 'Started',
          value: _start,
          firstDate: now.subtract(const Duration(days: 2)),
          lastDate: now,
          onChanged: (at) => setState(() => _start = at),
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
        Text(
          problem ??
              'You reach it ${Fmt.weekday(_start.add(Duration(hours: _hours)))} at ${Fmt.time(_start.add(Duration(hours: _hours)))}',
          style: context.text.bodyMedium?.copyWith(
            color: problem == null
                ? context.colors.onSurfaceVariant
                : context.colors.error,
          ),
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: problem != null
              ? null
              : () {
                  context.read<CollectionCubit<Fast>>().add(
                    Fast(id: newId(), goalHours: _hours, start: _start),
                  );
                  context.pop<void>();
                },
          child: const Text('Start fast'),
        ),
      ],
    );
  }
}
