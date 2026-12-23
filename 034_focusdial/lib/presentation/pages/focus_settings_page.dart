import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import '../cubits/prefs_cubit.dart';
import 'presets_page.dart';

class FocusSettingsPage extends StatelessWidget {
  const FocusSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PrefsCubit>();
    final prefs = cubit.state;
    return SettingsPage(
      appName: 'FocusDial',
      privacy: const [
        'Your sessions, notes and plans stay on this device.',
        'No account is needed and nothing is tracked.',
        'Copy your sessions as CSV from the history at any time.',
      ],
      sections: [
        SettingsSection(
          title: 'Focus',
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Daily goal',
                          style: context.text.bodyLarge,
                        ),
                      ),
                      Text(
                        formatMinutes(prefs.dailyGoal),
                        style: context.text.titleLarge,
                      ),
                    ],
                  ),
                  Slider(
                    value: prefs.dailyGoal.toDouble(),
                    min: 30,
                    max: 480,
                    divisions: 15,
                    semanticFormatterCallback: (v) => formatMinutes(v.round()),
                    onChanged: (v) =>
                        cubit.save(prefs.copyWith(dailyGoal: v.round())),
                  ),
                ],
              ),
            ),
            SwitchListTile(
              title: const Text('Start breaks automatically'),
              value: prefs.autoBreaks,
              onChanged: (v) => cubit.save(prefs.copyWith(autoBreaks: v)),
            ),
            SwitchListTile(
              title: const Text('Start next round automatically'),
              value: prefs.autoFocus,
              onChanged: (v) => cubit.save(prefs.copyWith(autoFocus: v)),
            ),
            SwitchListTile(
              title: const Text('Review each round'),
              subtitle: const Text('Rate your focus and leave a note'),
              value: prefs.review,
              onChanged: (v) => cubit.save(prefs.copyWith(review: v)),
            ),
            SwitchListTile(
              title: const Text('Vibrate when a phase ends'),
              value: prefs.haptics,
              onChanged: (v) => cubit.save(prefs.copyWith(haptics: v)),
            ),
            ListTile(
              title: const Text('Rhythms'),
              subtitle: const Text('Lengths of focus and breaks'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const PresetsPage()),
            ),
          ],
        ),
      ],
    );
  }
}
