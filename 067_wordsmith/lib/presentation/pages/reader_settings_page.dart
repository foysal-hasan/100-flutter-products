import 'package:wordsmith/core/core.dart';

import '../cubits/settings_cubit.dart';

class ReaderSettingsPage extends StatelessWidget {
  const ReaderSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ReaderSettingsCubit>();
    final settings = cubit.state;
    return SettingsPage(
      appName: 'Wordsmith',
      privacy: const [
        'Your lists, sentences and progress belong to you.',
        'Sentences in your notebook are never published.',
        'In this demo everything stays on this device.',
      ],
      sections: [
        SettingsSection(
          title: 'Learning',
          children: [
            ListTile(
              title: const Text('Daily goal'),
              subtitle: const Text('Answers a day'),
              trailing: DropdownButton<int>(
                value: settings.dailyGoal,
                underline: const SizedBox.shrink(),
                items: [
                  for (final n in {10, 20, 30, 50, 100, settings.dailyGoal})
                    DropdownMenuItem(value: n, child: Text('$n')),
                ],
                onChanged: (v) => cubit.save(settings.copyWith(dailyGoal: v)),
              ),
            ),
            ListTile(
              title: const Text('New words'),
              subtitle: const Text('Introduced a day'),
              trailing: QuantityStepper(
                value: settings.newPerDay,
                min: 0,
                max: 20,
                onChanged: (v) => cubit.save(settings.copyWith(newPerDay: v)),
              ),
            ),
            SwitchListTile(
              title: const Text('Forgive one wrong letter'),
              subtitle: const Text('In spelling quizzes'),
              value: settings.forgiveTypos,
              onChanged: (v) => cubit.save(settings.copyWith(forgiveTypos: v)),
            ),
            SwitchListTile(
              title: const Text('Show pronunciation'),
              value: settings.showPhonetic,
              onChanged: (v) => cubit.save(settings.copyWith(showPhonetic: v)),
            ),
          ],
        ),
      ],
    );
  }
}
