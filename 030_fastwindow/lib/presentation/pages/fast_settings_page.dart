import 'package:fastwindow/core/core.dart';

import '../../domain/intake.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/fast_context.dart';
import '../widgets/fields.dart';
import 'challenges_page.dart';
import 'safety_page.dart';

class FastSettingsPage extends StatelessWidget {
  const FastSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final cubit = context.read<PrefsCubit>();
    return SettingsPage(
      appName: 'FastWindow',
      privacy: const [
        'Fasts, meals and water are visible to your account only.',
        'FastWindow never asks for your weight and does not count calories.',
        'The app is a timer and a diary. It does not give medical advice.',
      ],
      sections: [
        SettingsSection(
          title: 'Timer',
          children: [
            SwitchListTile(
              title: const Text('Show seconds'),
              value: prefs.showsSeconds,
              onChanged: (on) => cubit.setShowsSeconds(enabled: on),
            ),
            ListTile(
              title: const Text('Challenges'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const ChallengesPage()),
            ),
            ListTile(
              title: const Text('Who should not fast'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<bool>(const SafetyPage()),
            ),
          ],
        ),
        SettingsSection(
          title: 'Water',
          children: [
            SliderTile(
              title: 'My daily goal',
              value: prefs.waterGoal.toDouble(),
              min: 500,
              max: 4000,
              step: 100,
              label: prefs.waterUnit.format(prefs.waterGoal),
              onChanged: (v) => cubit.setWaterGoal(v.round()),
            ),
            ListTile(
              title: const Text('Unit'),
              trailing: SegmentedButton<WaterUnit>(
                showSelectedIcon: false,
                segments: [
                  for (final unit in WaterUnit.values)
                    ButtonSegment(value: unit, label: Text(unit.label)),
                ],
                selected: {prefs.waterUnit},
                onSelectionChanged: (value) => cubit.setWaterUnit(value.first),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
