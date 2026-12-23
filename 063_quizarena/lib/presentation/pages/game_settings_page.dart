import 'package:quizarena/core/core.dart';

import '../cubits/prefs_cubit.dart';

/// Core settings page with the game preferences on top.
class GameSettingsPage extends StatelessWidget {
  const GameSettingsPage({super.key});

  @override
  Widget build(BuildContext context) => SettingsPage(
    appName: 'QuizArena',
    sections: const [_GameSection()],
    privacy: const [
      'Other players see your name, points and duel results.',
      'Your answers, mistakes and saved questions are visible only to you.',
      'Quiz codes contain the quiz and the name of its author. Share them '
          'with people you trust.',
      'Coins have no money value and cannot be bought.',
    ],
  );
}

class _GameSection extends StatelessWidget {
  const _GameSection();

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsCubit>();
    return SettingsSection(
      title: 'Game',
      children: [
        _Choices(
          title: 'Seconds per question',
          values: const [10, 20, 30, 45],
          selected: prefs.state.seconds,
          onSelected: (v) => prefs.change(seconds: v),
        ),
        _Choices(
          title: 'Questions in a quick game',
          values: const [5, 10, 15],
          selected: prefs.state.roundLength,
          onSelected: (v) => prefs.change(roundLength: v),
        ),
        SwitchListTile(
          title: const Text('Show explanations'),
          subtitle: const Text('A fact after every answer'),
          value: prefs.state.showExplanations,
          onChanged: (v) => prefs.change(showExplanations: v),
        ),
        SwitchListTile(
          title: const Text('Continue automatically'),
          subtitle: const Text('Next question after a short pause'),
          value: prefs.state.autoContinue,
          onChanged: (v) => prefs.change(autoContinue: v),
        ),
      ],
    );
  }
}

class _Choices extends StatelessWidget {
  const _Choices({
    required this.title,
    required this.values,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final List<int> values;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(16, 14, 0, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Text(title, style: context.text.bodyLarge),
        ChoiceChips<int>(
          values: values,
          selected: selected,
          onSelected: onSelected,
        ),
      ],
    ),
  );
}
