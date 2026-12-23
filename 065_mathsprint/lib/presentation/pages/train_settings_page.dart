import 'package:mathsprint/core/core.dart';

import '../cubits/prefs_cubit.dart';

/// Core settings page with the training preferences on top.
class TrainSettingsPage extends StatelessWidget {
  const TrainSettingsPage({super.key});

  @override
  Widget build(BuildContext context) => SettingsPage(
    appName: 'MathSprint',
    sections: const [_SprintSection(), _PadSection()],
    privacy: const [
      'No account is needed. Players are only a name and a sign.',
      'Runs, levels and tables stay on this device.',
      'There are no ads and no messages from other people.',
      'Deleting a player deletes all of their runs.',
    ],
  );
}

class _SprintSection extends StatelessWidget {
  const _SprintSection();

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsCubit>();
    return SettingsSection(
      title: 'Runs',
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 14, 0, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Text('Length of a sprint', style: context.text.bodyLarge),
              ChoiceChips<int>(
                values: const [30, 60, 90, 120],
                selected: prefs.state.sprintSeconds,
                labelOf: (s) => '$s s',
                onSelected: (s) => prefs.change(sprintSeconds: s),
              ),
            ],
          ),
        ),
        SwitchListTile(
          title: const Text('Race your best run'),
          subtitle: const Text('Shows your record in the second lane'),
          value: prefs.state.showRival,
          onChanged: (v) => prefs.change(showRival: v),
        ),
      ],
    );
  }
}

class _PadSection extends StatelessWidget {
  const _PadSection();

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsCubit>();
    return SettingsSection(
      title: 'Number pad',
      children: [
        SwitchListTile(
          title: const Text('Check automatically'),
          subtitle: const Text('No need to press the tick'),
          value: prefs.state.autoCheck,
          onChanged: (v) => prefs.change(autoCheck: v),
        ),
        SwitchListTile(
          title: const Text('Calculator order'),
          subtitle: const Text('7 8 9 in the top row'),
          value: prefs.state.calculatorPad,
          onChanged: (v) => prefs.change(calculatorPad: v),
        ),
      ],
    );
  }
}
