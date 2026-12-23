import 'package:stridemap/core/core.dart';

import '../../domain/run.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/run_context.dart';

class StrideSettingsPage extends StatelessWidget {
  const StrideSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final cubit = context.read<PrefsCubit>();
    return SettingsPage(
      appName: 'StrideMap',
      privacy: const [
        'Runs, shoes and plans belong to your account only. Nothing is shared.',
        'Routes are recorded only between Start and Finish.',
        'Body weight stays on this device and is used for calorie estimates.',
      ],
      sections: [
        SettingsSection(
          title: 'Running',
          children: [
            ListTile(
              title: const Text('Units'),
              trailing: SegmentedButton<DistanceUnit>(
                showSelectedIcon: false,
                segments: [
                  for (final unit in DistanceUnit.values)
                    ButtonSegment(value: unit, label: Text(unit.label)),
                ],
                selected: {prefs.unit},
                onSelectionChanged: (value) => cubit.setUnit(value.first),
              ),
            ),
            _SliderTile(
              title: 'Weekly goal',
              value: prefs.weeklyGoalKm,
              min: 5,
              max: 120,
              step: 5,
              label: prefs.unit.distance(prefs.weeklyGoalKm, decimals: 0),
              onChanged: cubit.setWeeklyGoal,
            ),
            _SliderTile(
              title: 'Body weight',
              value: prefs.weightKg,
              min: 35,
              max: 160,
              step: 1,
              label: '${prefs.weightKg.round()} kg',
              onChanged: cubit.setWeight,
            ),
            SwitchListTile(
              title: const Text('Countdown before start'),
              subtitle: const Text('Three seconds to pocket your phone'),
              value: prefs.countdown,
              onChanged: (value) => cubit.setCountdown(enabled: value),
            ),
            SwitchListTile(
              title: const Text('Week starts on Sunday'),
              value: prefs.firstDay == DateTime.sunday,
              onChanged: (value) =>
                  cubit.setFirstDay(value ? DateTime.sunday : DateTime.monday),
            ),
          ],
        ),
      ],
    );
  }
}

class _SliderTile extends StatelessWidget {
  const _SliderTile({
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.label,
    required this.onChanged,
  });

  final String title;
  final double value;
  final double min;
  final double max;
  final double step;
  final String label;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: context.text.bodyLarge)),
            Text(label, style: context.text.titleMedium),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: ((max - min) / step).round(),
          label: label,
          onChanged: onChanged,
        ),
      ],
    ),
  );
}
