import 'package:amora/core/core.dart';

import '../cubits/amora_settings_cubit.dart';
import 'filters_page.dart';
import 'safety_tips_page.dart';

/// Core settings plus discovery and chat preferences.
class AmoraSettingsPage extends StatelessWidget {
  const AmoraSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<AmoraSettingsCubit>();
    final settings = cubit.state;
    return SettingsPage(
      appName: 'Amora',
      privacy: const [
        'Your profile, chats and quiz answers are stored on this device by '
            'the built-in demo backend.',
        'Others see your age, never your date of birth.',
        'Your location is never read. Distances come from the demo profiles.',
        'Notes about dates are private. Quiz answers are only compared.',
        'Messages are checked for risks on the device and are not sent '
            'anywhere for it.',
      ],
      sections: [
        SettingsSection(
          title: 'Discovery',
          children: [
            ListTile(
              title: const Text('Filters'),
              subtitle: Text(
                'Age ${settings.preferences.minAge} to '
                '${settings.preferences.maxAge}, '
                'within ${settings.isMetric ? '${settings.preferences.maxDistanceKm} km' : '${(settings.preferences.maxDistanceKm / 1.609344).round()} miles'}',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const FiltersPage()),
            ),
            ListTile(
              title: const Text('Distances'),
              trailing: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: true, label: Text('km')),
                  ButtonSegment(value: false, label: Text('mi')),
                ],
                selected: {settings.isMetric},
                onSelectionChanged: (s) => cubit.setMetric(on: s.first),
              ),
            ),
          ],
        ),
        SettingsSection(
          title: 'Chats',
          children: [
            SwitchListTile(
              title: const Text('Safety hints'),
              subtitle: const Text('Warn about money, links and numbers'),
              value: settings.guardsMessages,
              onChanged: (on) => cubit.setGuardsMessages(on: on),
            ),
            SwitchListTile(
              title: const Text('Suggest first messages'),
              value: settings.suggestsOpeners,
              onChanged: (on) => cubit.setSuggestsOpeners(on: on),
            ),
            ListTile(
              title: const Text('Safety centre'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const SafetyTipsPage()),
            ),
          ],
        ),
      ],
    );
  }
}
