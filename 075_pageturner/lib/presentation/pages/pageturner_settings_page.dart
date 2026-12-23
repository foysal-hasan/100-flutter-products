import 'package:pageturner/core/core.dart';

import '../cubits/settings_cubit.dart';
import '../library_context.dart';
import '../widgets/page_style_sheet.dart';

class PageturnerSettingsPage extends StatelessWidget {
  const PageturnerSettingsPage({super.key});

  @override
  Widget build(BuildContext context) => const SettingsPage(
    appName: 'PageTurner',
    sections: [_ReadingSection(), _GoalSection()],
    privacy: [
      'Highlights, words and reading times are visible only to you.',
      'Reading speed is measured on this device to estimate time left.',
      'You can export everything as JSON at any time.',
    ],
  );
}

class _ReadingSection extends StatelessWidget {
  const _ReadingSection();

  @override
  Widget build(BuildContext context) {
    final settings = context.settings;
    return SettingsSection(
      title: 'Reading',
      children: [
        ListTile(
          title: const Text('Page style'),
          subtitle: Text(
            '${settings.theme.label}, ${settings.font.label.toLowerCase()}, '
            'size ${settings.fontSize.round()}',
          ),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => context.sheet<void>((_) => const PageStyleSheet()),
        ),
        SwitchListTile(
          title: const Text('Night page after nine'),
          value: settings.nightAfterNine,
          onChanged: (v) => context.read<SettingsCubit>().save(
            settings.copyWith(nightAfterNine: v),
          ),
        ),
      ],
    );
  }
}

class _GoalSection extends StatelessWidget {
  const _GoalSection();

  @override
  Widget build(BuildContext context) {
    final settings = context.settings;
    final cubit = context.read<SettingsCubit>();
    return SettingsSection(
      title: 'Goals',
      children: [
        _Stepper(
          title: 'Every day',
          value: '${settings.dailyGoal} minutes',
          onLower: settings.dailyGoal <= 5
              ? null
              : () => cubit.save(
                  settings.copyWith(dailyGoal: settings.dailyGoal - 5),
                ),
          onRaise: settings.dailyGoal >= 120
              ? null
              : () => cubit.save(
                  settings.copyWith(dailyGoal: settings.dailyGoal + 5),
                ),
        ),
        _Stepper(
          title: 'Every year',
          value: '${settings.yearlyGoal} books',
          onLower: settings.yearlyGoal <= 1
              ? null
              : () => cubit.save(
                  settings.copyWith(yearlyGoal: settings.yearlyGoal - 1),
                ),
          onRaise: settings.yearlyGoal >= 200
              ? null
              : () => cubit.save(
                  settings.copyWith(yearlyGoal: settings.yearlyGoal + 1),
                ),
        ),
      ],
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.title,
    required this.value,
    required this.onLower,
    required this.onRaise,
  });

  final String title;
  final String value;
  final VoidCallback? onLower;
  final VoidCallback? onRaise;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(title),
    subtitle: Text(value),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Less',
          onPressed: onLower,
          icon: const Icon(Icons.remove_rounded),
        ),
        IconButton(
          tooltip: 'More',
          onPressed: onRaise,
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
  );
}
