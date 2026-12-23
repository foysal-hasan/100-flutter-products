import 'package:nutrilog/core/core.dart';

import '../../domain/user_prefs.dart';
import '../cubits/prefs_cubit.dart';
import 'targets_page.dart';

class PreferencesPage extends StatelessWidget {
  const PreferencesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PrefsCubit>();
    final prefs = cubit.state;
    final target = context.watchDiary().targetOn(DateTime.now());
    return SettingsPage(
      appName: 'NutriLog',
      sections: [
        SettingsSection(
          title: 'Nutrition',
          children: [
            ListTile(
              title: const Text('Daily targets'),
              subtitle: Text(prefs.energy.format(target.calories)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const TargetsPage()),
            ),
            SwitchListTile(
              title: const Text('Exercise adds to my budget'),
              subtitle: const Text('Eat back what you burn'),
              value: prefs.countExercise,
              onChanged: (v) => cubit.save(prefs.copyWith(countExercise: v)),
            ),
            ListTile(
              title: const Text('Goal weight'),
              subtitle: Text(prefs.mass.format(prefs.goalWeight)),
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
          title: 'Units',
          children: [
            ListTile(
              title: const Text('Energy'),
              trailing: SegmentedButton<EnergyUnit>(
                showSelectedIcon: false,
                segments: [
                  for (final unit in EnergyUnit.values)
                    ButtonSegment(value: unit, label: Text(unit.name)),
                ],
                selected: {prefs.energy},
                onSelectionChanged: (v) =>
                    cubit.save(prefs.copyWith(energy: v.first)),
              ),
            ),
            ListTile(
              title: const Text('Body weight'),
              trailing: SegmentedButton<MassUnit>(
                showSelectedIcon: false,
                segments: [
                  for (final unit in MassUnit.values)
                    ButtonSegment(value: unit, label: Text(unit.name)),
                ],
                selected: {prefs.mass},
                onSelectionChanged: (v) =>
                    cubit.save(prefs.copyWith(mass: v.first)),
              ),
            ),
          ],
        ),
      ],
      privacy: const [
        'Your diary and weight are only used to show your own progress.',
        'Age, height and sex stay on this device and are used for one estimate.',
        'Export everything as JSON here, or your diary as CSV from Insights.',
        'Targets are general guidance and do not replace medical advice.',
      ],
    );
  }
}
