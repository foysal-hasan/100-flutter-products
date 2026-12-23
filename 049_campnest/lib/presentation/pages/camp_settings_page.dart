import 'package:campnest/core/core.dart';

import '../cubits/settings_cubit.dart';
import 'essentials_page.dart';

class CampSettingsPage extends StatelessWidget {
  const CampSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<SettingsCubit>();
    final s = cubit.state;
    return SettingsPage(
      appName: 'CampNest',
      privacy: const [
        'Hosts see your name, party size and message for stays you book.',
        'Packing lists and meal plans are visible only to you.',
        'No payment details are collected in this version.',
        'You can export or delete your data from Settings.',
      ],
      sections: [
        SettingsSection(
          title: 'Your usual party',
          children: [
            for (final (label, value, min, max, change) in [
              (
                'Guests',
                s.guests,
                1,
                6,
                (int v) => cubit.change(s.copyWith(guests: v)),
              ),
              (
                'Pets',
                s.pets,
                0,
                3,
                (int v) => cubit.change(s.copyWith(pets: v)),
              ),
            ])
              ListTile(
                title: Text(label),
                trailing: QuantityStepper(
                  value: value,
                  min: min,
                  max: max,
                  onChanged: change,
                ),
              ),
          ],
        ),
        SettingsSection(
          title: 'Planning',
          children: [
            SwitchListTile(
              title: const Text('Create packing lists'),
              subtitle: const Text('Automatically when you book'),
              value: s.autoPack,
              onChanged: (v) => cubit.change(s.copyWith(autoPack: v)),
            ),
            ListTile(
              title: const Text('Packing essentials'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const EssentialsPage()),
            ),
            SwitchListTile(
              title: const Text('Week starts on Monday'),
              value: s.weekStartsMonday,
              onChanged: (v) => cubit.change(s.copyWith(weekStartsMonday: v)),
            ),
          ],
        ),
      ],
    );
  }
}
