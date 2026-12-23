import 'package:nestling/core/core.dart';

import '../cubits/preferences_cubit.dart';

/// Core settings with the planner's own preferences.
class HomeSettingsPage extends StatelessWidget {
  const HomeSettingsPage({super.key});

  @override
  Widget build(BuildContext context) => const SettingsPage(
    appName: 'Nestling',
    sections: [_PlannerSection()],
    privacy: [
      'Room measurements and floor plans are visible to you only.',
      'Door and stair sizes are shared with the delivery crew of your order.',
      'Orders and addresses stay in your account until you delete it.',
      'We do not sell or share your data.',
    ],
  );
}

class _PlannerSection extends StatelessWidget {
  const _PlannerSection();

  @override
  Widget build(BuildContext context) {
    final preferences = context.watch<PreferencesCubit>();
    final state = preferences.state;
    return SettingsSection(
      title: 'Measuring and planning',
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: false, label: Text('Centimetres')),
                ButtonSegment(value: true, label: Text('Inches')),
              ],
              selected: {state.usesInches},
              onSelectionChanged: (values) =>
                  preferences.setInches(usesInches: values.first),
            ),
          ),
        ),
        SwitchListTile(
          title: const Text('Align with walls'),
          subtitle: const Text('Pieces snap to walls and a 5 cm grid'),
          value: state.snapsToWalls,
          onChanged: (value) => preferences.setSnapping(isOn: value),
        ),
        SwitchListTile(
          title: const Text('Check walkways'),
          subtitle: const Text('Warn when a gap is under 60 cm'),
          value: state.warnsWalkways,
          onChanged: (value) => preferences.setWalkways(isOn: value),
        ),
      ],
    );
  }
}
