import 'package:courseway/core/core.dart';

import '../cubits/prefs_cubit.dart';

/// Toggles for the seven weekdays.
class WeekdayPicker extends StatelessWidget {
  const WeekdayPicker({super.key});

  static const _names = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsCubit>();
    final days = prefs.state.rhythm.weekdays;
    return Row(
      children: [
        for (final (i, name) in _names.indexed)
          Expanded(
            child: Semantics(
              button: true,
              selected: days.contains(i + 1),
              label: name,
              excludeSemantics: true,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => prefs.toggleWeekday(i + 1),
                child: Container(
                  height: 42,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: days.contains(i + 1) ? context.colors.primary : null,
                    border: Border.all(
                      color: days.contains(i + 1)
                          ? context.colors.primary
                          : context.colors.outlineVariant,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    name.substring(0, 2),
                    style: context.text.labelLarge?.copyWith(
                      color: days.contains(i + 1)
                          ? context.colors.onPrimary
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Minutes per study day.
class MinutesPicker extends StatelessWidget {
  const MinutesPicker({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsCubit>();
    return ChoiceChips<int>(
      values: const [10, 15, 20, 30, 45],
      selected: prefs.state.rhythm.minutes,
      labelOf: (m) => '$m min',
      onSelected: prefs.setMinutes,
    );
  }
}
