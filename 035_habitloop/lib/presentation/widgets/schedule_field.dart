import 'package:habitloop/core/core.dart';

import '../../domain/schedule.dart';

class ScheduleField extends StatelessWidget {
  const ScheduleField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final Schedule value;
  final ValueChanged<Schedule> onChanged;

  static const _letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  Schedule _initial(ScheduleType type) => switch (type) {
    ScheduleType.weekdays => Schedule.daily,
    ScheduleType.perWeek => const Schedule.perWeek(3),
    ScheduleType.interval => const Schedule.interval(2),
  };

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ChoiceChips<ScheduleType>(
        values: ScheduleType.values,
        selected: value.type,
        labelOf: (t) => t.label,
        onSelected: (t) => onChanged(t == value.type ? value : _initial(t)),
      ),
      const SizedBox(height: Gap.md),
      switch (value.type) {
        ScheduleType.weekdays => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var day = 1; day <= 7; day++)
              _DayButton(
                letter: _letters[day - 1],
                label: Fmt.pattern('EEEE', DateTime(2024, 1, day)),
                selected: value.days.contains(day),
                onTap: () => onChanged(
                  Schedule.weekdays(
                    value.days.contains(day)
                        ? value.days.difference({day})
                        : {...value.days, day},
                  ),
                ),
              ),
          ],
        ),
        ScheduleType.perWeek => _CountRow(
          label: value.label,
          value: value.count,
          max: 6,
          onChanged: (n) => onChanged(Schedule.perWeek(n)),
        ),
        ScheduleType.interval => _CountRow(
          label: value.label,
          value: value.count,
          min: 2,
          max: 30,
          onChanged: (n) => onChanged(Schedule.interval(n)),
        ),
      },
    ],
  );
}

class _DayButton extends StatelessWidget {
  const _DayButton({
    required this.letter,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String letter;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: CircleAvatar(
        radius: 21,
        backgroundColor: selected
            ? context.colors.primary
            : context.colors.outlineVariant,
        child: Text(
          letter,
          style: context.text.titleSmall?.copyWith(
            color: selected ? context.colors.onPrimary : null,
          ),
        ),
      ),
    ),
  );
}

class _CountRow extends StatelessWidget {
  const _CountRow({
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
    this.min = 1,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(label, style: context.text.bodyLarge)),
      QuantityStepper(value: value, min: min, max: max, onChanged: onChanged),
    ],
  );
}
