import 'package:pulsefit/core/core.dart';

import '../../domain/units.dart';
import '../cubits/prefs_cubit.dart';

class PreferencesPage extends StatelessWidget {
  const PreferencesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PrefsCubit>();
    final prefs = cubit.state;
    return SettingsPage(
      appName: 'PulseFit',
      sections: [
        SettingsSection(
          title: 'Training',
          children: [
            ListTile(
              title: const Text('Weekly goal'),
              subtitle: const Text('Workouts per week'),
              trailing: QuantityStepper(
                value: prefs.weeklyGoal,
                max: 7,
                onChanged: (v) => cubit.save(prefs.copyWith(weeklyGoal: v)),
              ),
            ),
            ListTile(
              title: const Text('Units'),
              trailing: SegmentedButton<WeightUnit>(
                showSelectedIcon: false,
                segments: [
                  for (final unit in WeightUnit.values)
                    ButtonSegment(value: unit, label: Text(unit.label)),
                ],
                selected: {prefs.unit},
                onSelectionChanged: (v) =>
                    cubit.save(prefs.copyWith(unit: v.first)),
              ),
            ),
            ListTile(
              title: const Text('Goal weight'),
              subtitle: Text(prefs.unit.format(prefs.goalWeight)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (label, icon, by) in const [
                    ('Lower goal weight', Icons.remove_rounded, -0.5),
                    ('Raise goal weight', Icons.add_rounded, 0.5),
                  ])
                    IconButton(
                      tooltip: label,
                      onPressed: () => cubit.save(
                        prefs.copyWith(
                          goalWeight: (prefs.goalWeight + by).clamp(35, 200),
                        ),
                      ),
                      icon: Icon(icon),
                    ),
                ],
              ),
            ),
          ],
        ),
        SettingsSection(
          title: 'Rest timer',
          children: [
            SwitchListTile(
              title: const Text('Start automatically'),
              subtitle: const Text('Count down after each working set'),
              value: prefs.autoRest,
              onChanged: (v) => cubit.save(prefs.copyWith(autoRest: v)),
            ),
            ListTile(
              title: const Text('Default rest'),
              subtitle: const Text('For exercises you add'),
              trailing: DropdownButton<int>(
                value: prefs.restSeconds,
                underline: const SizedBox.shrink(),
                items: [
                  for (final s in const [30, 45, 60, 90, 120, 180])
                    DropdownMenuItem(value: s, child: Text('$s s')),
                ],
                onChanged: (v) => cubit.save(prefs.copyWith(restSeconds: v)),
              ),
            ),
          ],
        ),
      ],
      privacy: const [
        'Workouts and measurements are used only to show your own progress.',
        'An unfinished workout is stored on this device until you finish or discard it.',
        'Export a full copy of your data at any time.',
        'Deleting your account removes your sign-in. Reset demo data to clear local records.',
      ],
    );
  }
}
