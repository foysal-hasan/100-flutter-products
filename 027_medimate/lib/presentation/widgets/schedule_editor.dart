import 'package:medimate/core/core.dart';

import '../../domain/medication.dart';
import '../../domain/schedule_draft.dart';
import 'fields.dart';
import 'med_context.dart';

class ScheduleEditor extends StatelessWidget {
  const ScheduleEditor({
    super.key,
    required this.draft,
    required this.onChanged,
  });

  final ScheduleDraft draft;
  final ValueChanged<ScheduleDraft> onChanged;

  /// Adds a time, or moves [old] to another one.
  Future<void> _pickTime(BuildContext context, {int? old}) async {
    final initial = old ?? 1200;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
    );
    if (picked == null) return;
    onChanged(
      draft.copyWith(
        times: {
          ...draft.times.where((t) => t != old),
          picked.hour * 60 + picked.minute,
        }.toList()..sort(),
      ),
    );
  }

  void _toggleDay(int day) => onChanged(
    draft.copyWith(
      weekdays: draft.weekdays.contains(day)
          ? draft.weekdays.where((d) => d != day).toList()
          : ([...draft.weekdays, day]..sort()),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChoiceChips<Repeat>(
          values: Repeat.values,
          selected: draft.repeat,
          labelOf: (r) => r.label,
          onSelected: (r) => onChanged(draft.copyWith(repeat: r)),
        ),
        const SizedBox(height: 14),
        if (draft.repeat == Repeat.weekdays) ...[
          Row(
            spacing: 6,
            children: [
              for (final (i, name) in const [
                'M',
                'T',
                'W',
                'T',
                'F',
                'S',
                'S',
              ].indexed)
                Expanded(
                  child: _DayToggle(
                    label: name,
                    isOn: draft.weekdays.contains(i + 1),
                    onTap: () => _toggleDay(i + 1),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
        ],
        if (draft.repeat == Repeat.interval)
          _StepperRow(
            label: 'Every ${draft.intervalDays} days',
            value: draft.intervalDays,
            min: 2,
            max: 90,
            onChanged: (n) => onChanged(draft.copyWith(intervalDays: n)),
          ),
        if (draft.repeat == Repeat.asNeeded) ...[
          _LimitRow(
            label: 'Hours between doses',
            value: draft.minHoursBetween,
            initial: 6,
            onChanged: (n) =>
                onChanged(draft.copyWith(minHoursBetween: () => n)),
          ),
          _LimitRow(
            label: 'Most in 24 hours',
            value: draft.maxPerDay,
            initial: 4,
            onChanged: (n) => onChanged(draft.copyWith(maxPerDay: () => n)),
          ),
          Text(
            'Copy limits from the label or your prescriber. MediMate does not suggest any.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
        ] else ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final time in draft.times)
                InputChip(
                  label: Text(prefs.clock(time)),
                  tooltip: 'Change time',
                  onPressed: () => _pickTime(context, old: time),
                  onDeleted: draft.times.length == 1
                      ? null
                      : () => onChanged(
                          draft.copyWith(
                            times: draft.times.where((t) => t != time).toList(),
                          ),
                        ),
                ),
              ActionChip(
                avatar: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add time'),
                onPressed: () => _pickTime(context),
              ),
            ],
          ),
          const SizedBox(height: 14),
        ],
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: DateTimeField(
                label: 'First day',
                withTime: false,
                compact: true,
                value: draft.startDate,
                onChanged: (d) => onChanged(draft.copyWith(startDate: d)),
              ),
            ),
            Expanded(
              child: DateTimeField(
                label: 'Last day',
                withTime: false,
                compact: true,
                emptyText: 'Ongoing',
                value: draft.endDate,
                firstDate: draft.startDate,
                onChanged: (d) => onChanged(draft.copyWith(endDate: () => d)),
                onCleared: () => onChanged(draft.copyWith(endDate: () => null)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DayToggle extends StatelessWidget {
  const _DayToggle({
    required this.label,
    required this.isOn,
    required this.onTap,
  });

  final String label;
  final bool isOn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Ink(
      height: 44,
      decoration: BoxDecoration(
        color: isOn
            ? context.colors.primary
            : context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Center(
        child: Text(
          label,
          style: context.text.labelLarge?.copyWith(
            color: isOn ? context.colors.onPrimary : null,
          ),
        ),
      ),
    ),
  );
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      children: [
        Expanded(child: Text(label, style: context.text.bodyLarge)),
        QuantityStepper(value: value, min: min, max: max, onChanged: onChanged),
      ],
    ),
  );
}

/// Optional number with a switch.
class _LimitRow extends StatelessWidget {
  const _LimitRow({
    required this.label,
    required this.value,
    required this.initial,
    required this.onChanged,
  });

  final String label;
  final int? value;
  final int initial;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(value == null ? label : '$label: $value'),
        value: value != null,
        onChanged: (on) => onChanged(on ? initial : null),
      ),
      if (value != null)
        Slider(
          value: value!.toDouble(),
          min: 1,
          max: 24,
          divisions: 23,
          label: '$value',
          onChanged: (v) => onChanged(v.round()),
        ),
    ],
  );
}
