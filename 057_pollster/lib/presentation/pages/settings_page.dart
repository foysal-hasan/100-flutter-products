import 'package:pollster/core/core.dart';

import '../../domain/poll.dart';
import '../cubits/settings_cubit.dart';
import '../poll_scope.dart';
import 'restricted_page.dart';

class PollSettingsPage extends StatelessWidget {
  const PollSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<SettingsCubit>();
    final settings = cubit.state;
    final view = context.watchPolls();
    final restricted = view.members.where((m) => view.isQuiet(m.id)).length;
    return SettingsPage(
      appName: 'Pollster',
      sections: [
        SettingsSection(
          title: 'Voting',
          children: [
            ListTile(
              title: const Text('Age group'),
              subtitle: const Text('Counted anonymously in results by age'),
              trailing: DropdownButtonHideUnderline(
                child: DropdownButton<AgeBand?>(
                  value: settings.age,
                  borderRadius: BorderRadius.circular(16),
                  items: [
                    const DropdownMenuItem(child: Text('Private')),
                    for (final band in AgeBand.values)
                      DropdownMenuItem(value: band, child: Text(band.label)),
                  ],
                  onChanged: (band) =>
                      cubit.save(settings.copyWith(age: () => band)),
                ),
              ),
            ),
            SwitchListTile(
              title: const Text('Ask me to guess the winner'),
              subtitle: const Text('Shown in the spotlight before you vote'),
              value: settings.remindGuess,
              onChanged: (on) => cubit.save(settings.copyWith(remindGuess: on)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Spotlight',
          children: [
            SwitchListTile(
              title: const Text('Move on after voting'),
              value: settings.autoAdvance,
              onChanged: (on) => cubit.save(settings.copyWith(autoAdvance: on)),
            ),
            SwitchListTile(
              title: const Text('Hide polls I answered'),
              value: settings.hideVoted,
              onChanged: (on) => cubit.save(settings.copyWith(hideVoted: on)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Asking and people',
          children: [
            ListTile(
              title: const Text('New polls run for'),
              trailing: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: settings.runDays,
                  borderRadius: BorderRadius.circular(16),
                  items: [
                    for (final d in const [1, 3, 7, 14])
                      DropdownMenuItem(
                        value: d,
                        child: Text(d == 1 ? '1 day' : '$d days'),
                      ),
                  ],
                  onChanged: (d) => cubit.save(settings.copyWith(runDays: d)),
                ),
              ),
            ),
            ListTile(
              title: const Text('Muted and blocked'),
              trailing: Text('$restricted'),
              onTap: () => context.push<void>(const RestrictedPage()),
            ),
          ],
        ),
      ],
      privacy: const [
        'Authors see totals, never who picked which answer.',
        'If you comment after voting, your comment shows the side you took.',
        'Your age group is only sent when you choose one, and only as part of a total.',
        'Saved polls, guesses, mutes and blocks are visible only to you.',
      ],
    );
  }
}
