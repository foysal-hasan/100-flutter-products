import 'package:starchart/core/core.dart';

import '../cubits/settings_cubit.dart';
import '../sky_context.dart';
import 'sites_page.dart';

class SkySettingsPage extends StatelessWidget {
  const SkySettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<SkySettingsCubit>();
    final settings = cubit.state;
    return SettingsPage(
      appName: 'StarChart',
      privacy: const [
        'StarChart never reads your location. You type in the places you observe from.',
        'Your log and birthday stay on this device.',
        'Positions are calculated on the phone, without a connection.',
      ],
      sections: [
        SettingsSection(
          title: 'Observing',
          children: [
            ListTile(
              leading: const Icon(Icons.place_outlined),
              title: const Text('Observing site'),
              subtitle: Text(context.watchSky().site.name),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const SitesPage()),
            ),
            SwitchListTile(
              title: const Text('Red light'),
              subtitle: const Text('Keeps your eyes used to the dark'),
              value: settings.isRedLight,
              onChanged: (v) => cubit.save(settings.copyWith(isRedLight: v)),
            ),
            SwitchListTile(
              title: const Text('Imperial units'),
              subtitle: const Text('Miles, pounds and Fahrenheit'),
              value: settings.isImperial,
              onChanged: (v) => cubit.save(settings.copyWith(isImperial: v)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Sky map',
          children: [
            SwitchListTile(
              title: const Text('Constellation lines'),
              value: settings.showLines,
              onChanged: (v) => cubit.save(settings.copyWith(showLines: v)),
            ),
            SwitchListTile(
              title: const Text('Constellation names'),
              value: settings.showNames,
              onChanged: (v) => cubit.save(settings.copyWith(showNames: v)),
            ),
          ],
        ),
      ],
    );
  }
}
