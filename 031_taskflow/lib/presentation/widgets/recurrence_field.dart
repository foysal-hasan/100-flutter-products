import 'package:taskflow/core/core.dart';

import '../../domain/recurrence.dart';

/// Repeat rule editor: a unit and, once chosen, an interval.
class RecurrenceField extends StatelessWidget {
  const RecurrenceField({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final Recurrence? value;
  final bool enabled;
  final ValueChanged<Recurrence?> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      DropdownButtonFormField<RecurrenceUnit?>(
        key: ValueKey(value?.unit),
        initialValue: value?.unit,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'Repeat',
          enabled: enabled,
          helperText: enabled ? null : 'Set a date to repeat this task',
        ),
        items: [
          const DropdownMenuItem(child: Text('Does not repeat')),
          for (final unit in RecurrenceUnit.values)
            DropdownMenuItem(
              value: unit,
              child: Text('Every ${unit.singular}'),
            ),
        ],
        onChanged: enabled
            ? (unit) => onChanged(unit == null ? null : Recurrence(unit))
            : null,
      ),
      if (value case final rule?) ...[
        const SizedBox(height: Gap.sm),
        Row(
          children: [
            Expanded(child: Text(rule.label, style: context.text.bodyLarge)),
            QuantityStepper(
              value: rule.every,
              max: 30,
              onChanged: (every) =>
                  onChanged(Recurrence(rule.unit, every: every)),
            ),
          ],
        ),
      ],
    ],
  );
}
