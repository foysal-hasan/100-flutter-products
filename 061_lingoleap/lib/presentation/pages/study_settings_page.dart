import 'package:lingoleap/core/core.dart';

import '../cubits/prefs_cubit.dart';

/// Core settings page with the study preferences on top.
class StudySettingsPage extends StatelessWidget {
  const StudySettingsPage({super.key});

  @override
  Widget build(BuildContext context) => SettingsPage(
    appName: 'LingoLeap',
    sections: const [_GoalSection(), _ExerciseSection()],
    privacy: const [
      'Your progress, notes and mistakes are used only to plan your reviews.',
      'League members see your name and weekly XP, never your answers.',
      'What you type in exercises stays with your session history.',
      'You can export or delete everything from settings.',
    ],
  );
}

class _GoalSection extends StatelessWidget {
  const _GoalSection();

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsCubit>();
    return SettingsSection(
      title: 'Study plan',
      children: [
        _Choices(
          title: 'Daily goal',
          child: ChoiceChips<int>(
            values: const [10, 20, 30, 50, 80],
            selected: prefs.state.dailyGoal,
            labelOf: (v) => '$v XP',
            onSelected: (v) => prefs.change(dailyGoal: v),
          ),
        ),
        _Choices(
          title: 'Words per practice',
          child: ChoiceChips<int>(
            values: const [5, 10, 15, 20],
            selected: prefs.state.reviewSize,
            onSelected: (v) => prefs.change(reviewSize: v),
          ),
        ),
      ],
    );
  }
}

class _Choices extends StatelessWidget {
  const _Choices({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(16, 14, 0, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Text(title, style: context.text.bodyLarge),
        child,
      ],
    ),
  );
}

class _ExerciseSection extends StatelessWidget {
  const _ExerciseSection();

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsCubit>();
    return SettingsSection(
      title: 'Exercises',
      children: [
        SwitchListTile(
          title: const Text('Typing exercises'),
          subtitle: const Text('Turn off to use tap-only sessions'),
          value: prefs.state.typing,
          onChanged: (v) => prefs.change(typing: v),
        ),
        SwitchListTile(
          title: const Text('Strict accents'),
          subtitle: const Text('Count a missing accent as a mistake'),
          value: prefs.state.strictAccents,
          onChanged: prefs.state.typing
              ? (v) => prefs.change(strictAccents: v)
              : null,
        ),
      ],
    );
  }
}
