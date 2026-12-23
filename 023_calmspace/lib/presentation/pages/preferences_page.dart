import 'package:calmspace/core/core.dart';

import '../cubits/prefs_cubit.dart';

class PreferencesPage extends StatelessWidget {
  const PreferencesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PrefsCubit>();
    final prefs = context.prefs;
    return SettingsPage(
      appName: 'Calmspace',
      sections: [
        SettingsSection(
          title: 'Practice',
          children: [
            ListTile(
              title: const Text('Daily goal'),
              subtitle: const Text('Minutes'),
              trailing: QuantityStepper(
                value: prefs.goalMinutes,
                max: 60,
                onChanged: (v) => cubit.save(prefs.copyWith(goalMinutes: v)),
              ),
            ),
            ListTile(
              title: const Text('Usual length'),
              subtitle: const Text('Shapes your suggestions'),
              trailing: DropdownButton<int>(
                value: prefs.preferredMinutes,
                underline: const SizedBox.shrink(),
                items: [
                  for (final m in const [3, 5, 8, 12, 18])
                    DropdownMenuItem(value: m, child: Text('$m min')),
                ],
                onChanged: (v) =>
                    cubit.save(prefs.copyWith(preferredMinutes: v)),
              ),
            ),
            SwitchListTile(
              title: const Text('Forgive a missed day'),
              subtitle: const Text('Once for every seven days you practise'),
              value: prefs.grace,
              onChanged: (v) => cubit.save(prefs.copyWith(grace: v)),
            ),
          ],
        ),
        SettingsSection(
          title: 'While you sit',
          children: [
            SwitchListTile(
              title: const Text('Show remaining time'),
              value: prefs.showCountdown,
              onChanged: (v) => cubit.save(prefs.copyWith(showCountdown: v)),
            ),
            SwitchListTile(
              title: const Text('Gentle vibration'),
              subtitle: const Text('For breath changes, pulses and the end'),
              value: prefs.haptics,
              onChanged: (v) => cubit.save(prefs.copyWith(haptics: v)),
            ),
          ],
        ),
      ],
      privacy: const [
        'Your journal and check-ins are only shown to you.',
        'Mood patterns are worked out on this device.',
        'Export a full copy of your data at any time.',
        'Calmspace supports wellbeing. It does not replace professional care.',
      ],
    );
  }
}
