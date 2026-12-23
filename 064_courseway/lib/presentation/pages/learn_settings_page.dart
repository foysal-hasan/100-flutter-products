import 'package:courseway/core/core.dart';

import '../cubits/prefs_cubit.dart';
import '../widgets/rhythm_editor.dart';

/// Core settings page with the study preferences on top.
class LearnSettingsPage extends StatelessWidget {
  const LearnSettingsPage({super.key});

  @override
  Widget build(BuildContext context) => SettingsPage(
    appName: 'Courseway',
    sections: const [_RhythmSection(), _ReadingSection()],
    privacy: const [
      'Notes, projects and quiz answers are visible only to you.',
      'Questions, answers and reviews are public and show your name.',
      'Study time is used for your plan and your statistics, nothing else.',
      'Deleting your account removes your progress and certificates.',
    ],
  );
}

class _RhythmSection extends StatelessWidget {
  const _RhythmSection();

  @override
  Widget build(BuildContext context) {
    final goal = context.watch<PrefsCubit>().state.rhythm.weeklyMinutes;
    return SettingsSection(
      title: 'Study rhythm',
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(12, 14, 12, 14),
          child: WeekdayPicker(),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(14, 14, 0, 14),
          child: MinutesPicker(),
        ),
        ListTile(
          title: const Text('Weekly goal'),
          trailing: Text('$goal min', style: context.text.titleSmall),
        ),
      ],
    );
  }
}

class _ReadingSection extends StatelessWidget {
  const _ReadingSection();

  static const _labels = ['Small', 'Normal', 'Large', 'Larger'];

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsCubit>();
    return SettingsSection(
      title: 'Lesson text',
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 14, 0, 14),
          child: ChoiceChips<double>(
            values: LearnPrefs.textScales,
            selected: prefs.state.textScale,
            labelOf: (s) => _labels[LearnPrefs.textScales.indexOf(s)],
            onSelected: prefs.setTextScale,
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          child: Text(
            'Short lessons, read at your own pace.',
            textScaler: TextScaler.linear(prefs.state.textScale),
            style: context.text.bodyLarge?.copyWith(fontSize: 17),
          ),
        ),
      ],
    );
  }
}
