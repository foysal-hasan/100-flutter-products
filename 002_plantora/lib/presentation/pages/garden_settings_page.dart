import 'package:plantora/core/core.dart';

import '../cubits/preferences_cubit.dart';

/// Core settings with the garden's own preferences.
class GardenSettingsPage extends StatelessWidget {
  const GardenSettingsPage({super.key});

  @override
  Widget build(BuildContext context) => const SettingsPage(
    appName: 'Plantora',
    sections: [_CareSection()],
    privacy: [
      'Your garden, notes and care log belong to your account only.',
      'Care dates are calculated on this device.',
      'Addresses are used for deliveries and nothing else.',
      'We do not sell or share your data.',
    ],
  );
}

class _CareSection extends StatelessWidget {
  const _CareSection();

  @override
  Widget build(BuildContext context) {
    final preferences = context.watch<PreferencesCubit>();
    final state = preferences.state;
    return SettingsSection(
      title: 'Garden',
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Text('Seasons follow the', style: context.text.bodyLarge),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: false, label: Text('Northern half')),
                  ButtonSegment(value: true, label: Text('Southern half')),
                ],
                selected: {state.isSouthern},
                onSelectionChanged: (values) =>
                    preferences.setSouthern(isSouthern: values.first),
              ),
            ],
          ),
        ),
        SwitchListTile(
          title: const Text('Pets at home'),
          subtitle: const Text('Warn about toxic plants in the shop'),
          value: state.hasPets,
          onChanged: (value) => preferences.setPets(hasPets: value),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Text('Show upcoming care for', style: context.text.bodyLarge),
              SegmentedButton<int>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 3, label: Text('3 days')),
                  ButtonSegment(value: 7, label: Text('7 days')),
                  ButtonSegment(value: 14, label: Text('14 days')),
                ],
                selected: {state.lookAheadDays},
                onSelectionChanged: (values) =>
                    preferences.setLookAhead(values.first),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
