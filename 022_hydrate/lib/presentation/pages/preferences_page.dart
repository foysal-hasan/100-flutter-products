import 'package:hydrate/core/core.dart';

import '../../domain/user_prefs.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/rhythm_tiles.dart';
import 'goal_page.dart';
import 'reminders_page.dart';

class PreferencesPage extends StatelessWidget {
  const PreferencesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PrefsCubit>();
    final prefs = cubit.state;
    final goal = context.watchBook().baseGoalOn(DateTime.now());
    return SettingsPage(
      appName: 'Hydrate',
      sections: [
        SettingsSection(
          title: 'Hydration',
          children: [
            ListTile(
              title: const Text('Daily goal'),
              trailing: Text(
                prefs.unit.large(goal),
                style: context.text.titleMedium,
              ),
              onTap: () => context.push<void>(const GoalPage()),
            ),
            ListTile(
              title: const Text('Units'),
              trailing: SegmentedButton<VolumeUnit>(
                showSelectedIcon: false,
                segments: [
                  for (final unit in VolumeUnit.values)
                    ButtonSegment(
                      value: unit,
                      label: Text(unit.name),
                      tooltip: unit.label,
                    ),
                ],
                selected: {prefs.unit},
                onSelectionChanged: (v) =>
                    cubit.save(prefs.copyWith(unit: v.first)),
              ),
            ),
            ListTile(
              title: const Text('Caffeine limit'),
              subtitle: const Text('400 mg is a common limit for adults'),
              trailing: DropdownButton<int>(
                value: prefs.caffeineLimit,
                underline: const SizedBox.shrink(),
                items: [
                  for (final mg in const [100, 200, 300, 400])
                    DropdownMenuItem(value: mg, child: Text('$mg mg')),
                ],
                onChanged: (v) => cubit.save(prefs.copyWith(caffeineLimit: v)),
              ),
            ),
          ],
        ),
        SettingsSection(
          title: 'Your day',
          children: [
            const RhythmTiles(),
            ListTile(
              title: const Text('Reminders'),
              subtitle: Text(
                prefs.reminders ? 'Every ${prefs.everyMinutes} min' : 'Off',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const RemindersPage()),
            ),
          ],
        ),
      ],
      privacy: const [
        'No account is needed. Your drinks stay with this app.',
        'Body weight is used only to suggest a goal and never leaves the device.',
        'Export everything as JSON here, or as CSV from Insights.',
      ],
    );
  }
}
