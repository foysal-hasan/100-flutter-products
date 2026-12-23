import 'package:velour/core/core.dart';

import '../widgets/house_widgets.dart';
import '../cubits/preferences_cubit.dart';

/// Core settings with the house's own preferences.
class HouseSettingsPage extends StatelessWidget {
  const HouseSettingsPage({super.key});

  @override
  Widget build(BuildContext context) => const SettingsPage(
    appName: 'Velour',
    sections: [_ShopSection()],
    privacy: [
      'Measurements are used for sizes and tailoring, never for advertising.',
      'Looks, plans and wears are visible to you only. A stylist sees a look '
          'when you attach it to an appointment.',
      'Orders and addresses stay in your account until you delete it.',
      'We do not sell or share your data.',
    ],
  );
}

class _ShopSection extends StatelessWidget {
  const _ShopSection();

  @override
  Widget build(BuildContext context) {
    final preferences = context.watch<PreferencesCubit>();
    final state = preferences.state;
    return SettingsSection(
      title: 'House',
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Text('Measurements in', style: context.text.bodyLarge),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                style: segmentStyle(context),
                segments: const [
                  ButtonSegment(value: false, label: Text('Centimetres')),
                  ButtonSegment(value: true, label: Text('Inches')),
                ],
                selected: {state.usesInches},
                onSelectionChanged: (values) =>
                    preferences.setInches(usesInches: values.first),
              ),
            ],
          ),
        ),
        SwitchListTile(
          title: const Text('Hide sold-out pieces'),
          value: state.hidesSoldOut,
          onChanged: (value) => preferences.setHidesSoldOut(hides: value),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Text(
                'Point out pieces not worn for',
                style: context.text.bodyLarge,
              ),
              SegmentedButton<int>(
                showSelectedIcon: false,
                style: segmentStyle(context),
                segments: const [
                  ButtonSegment(value: 30, label: Text('30 days')),
                  ButtonSegment(value: 45, label: Text('45 days')),
                  ButtonSegment(value: 90, label: Text('90 days')),
                ],
                selected: {state.idleDays},
                onSelectionChanged: (values) =>
                    preferences.setIdleDays(values.first),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
