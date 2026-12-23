import 'package:volunteerly/core/core.dart';

import '../../domain/opportunity.dart';

/// Sheet for one new shift. Pops with it.
class ShiftForm extends StatefulWidget {
  const ShiftForm({super.key});

  @override
  State<ShiftForm> createState() => _ShiftFormState();
}

class _ShiftFormState extends State<ShiftForm> {
  late DateTime _start = _nextWeek();
  int _hours = 2;
  int _capacity = 8;

  static DateTime _nextWeek() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 7, 10);
  }

  Future<void> _pick() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(now.year, now.month, now.day + 1),
      lastDate: DateTime(now.year + 1, now.month, now.day),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_start),
    );
    if (time == null || !mounted) return;
    setState(
      () => _start = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('New shift', style: context.text.headlineSmall),
      const SizedBox(height: Gap.lg),
      OutlinedButton.icon(
        onPressed: _pick,
        icon: const Icon(Icons.event_rounded),
        label: Text('${Fmt.weekday(_start)}, ${Fmt.time(_start)}'),
      ),
      const SizedBox(height: Gap.lg),
      Row(
        children: [
          Expanded(child: Text('Hours', style: context.text.titleMedium)),
          QuantityStepper(
            value: _hours,
            max: 8,
            onChanged: (v) => setState(() => _hours = v),
          ),
        ],
      ),
      const SizedBox(height: Gap.md),
      Row(
        children: [
          Expanded(child: Text('Places', style: context.text.titleMedium)),
          QuantityStepper(
            value: _capacity,
            max: 60,
            onChanged: (v) => setState(() => _capacity = v),
          ),
        ],
      ),
      const SizedBox(height: Gap.xl),
      FilledButton(
        onPressed: () => context.pop(
          Shift(
            id: newId(),
            start: _start,
            hours: _hours.toDouble(),
            capacity: _capacity,
          ),
        ),
        child: const Text('Add shift'),
      ),
    ],
  );
}
