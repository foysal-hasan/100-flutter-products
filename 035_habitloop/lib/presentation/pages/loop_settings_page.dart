import 'package:habitloop/core/core.dart';

import '../cubits/loop_prefs_cubit.dart';
import 'pauses_page.dart';

class LoopSettingsPage extends StatelessWidget {
  const LoopSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<LoopPrefsCubit>();
    final prefs = cubit.state;
    return SettingsPage(
      appName: 'HabitLoop',
      privacy: const [
        'Habits, moods and notes are visible to you only.',
        'Insights are worked out on this device.',
        'HabitLoop contains no advertising or analytics trackers.',
        'Export or delete everything from Settings at any time.',
      ],
      sections: [
        SettingsSection(
          title: 'Your day',
          children: [
            ListTile(
              title: const Text('A new day starts at'),
              subtitle: Text(
                prefs.dayStartHour == 0
                    ? 'Midnight'
                    : '${prefs.dayStartHour}:00, for late evenings',
              ),
              trailing: QuantityStepper(
                value: prefs.dayStartHour,
                min: 0,
                max: 6,
                onChanged: (v) => cubit.save(prefs.copyWith(dayStartHour: v)),
              ),
            ),
            SwitchListTile(
              title: const Text('Hide finished habits'),
              subtitle: const Text('Show only what is left today'),
              value: prefs.hideDone,
              onChanged: (v) => cubit.save(prefs.copyWith(hideDone: v)),
            ),
            SwitchListTile(
              title: const Text('Celebrate closed loops'),
              value: prefs.celebrate,
              onChanged: (v) => cubit.save(prefs.copyWith(celebrate: v)),
            ),
            SwitchListTile(
              title: const Text('Vibrate on completion'),
              value: prefs.haptics,
              onChanged: (v) => cubit.save(prefs.copyWith(haptics: v)),
            ),
            ListTile(
              title: const Text('Breaks'),
              subtitle: const Text('Pause everything while you are away'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const PausesPage()),
            ),
          ],
        ),
      ],
    );
  }
}
