import 'package:bookclub/core/core.dart';

import '../cubits/settings_cubit.dart';
import '../room_scope.dart';
import 'restricted_page.dart';

class ReaderSettingsPage extends StatelessWidget {
  const ReaderSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<SettingsCubit>();
    final settings = cubit.state;
    final room = context.watchRoom();
    final restricted = room.members.where((m) => room.isQuiet(m.id)).length;
    return SettingsPage(
      appName: 'BookClub',
      sections: [
        SettingsSection(
          title: 'Goals',
          children: [
            ListTile(
              title: const Text('Books this year'),
              trailing: QuantityStepper(
                value: settings.yearGoal,
                max: 200,
                onChanged: (v) => cubit.save(settings.copyWith(yearGoal: v)),
              ),
            ),
            ListTile(
              title: const Text('Pages a day'),
              trailing: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: settings.dailyPages,
                  borderRadius: BorderRadius.circular(8),
                  items: [
                    for (final n in const [10, 20, 30, 50, 75, 100])
                      DropdownMenuItem(value: n, child: Text('$n')),
                  ],
                  onChanged: (n) =>
                      cubit.save(settings.copyWith(dailyPages: n)),
                ),
              ),
            ),
          ],
        ),
        SettingsSection(
          title: 'Clubs',
          children: [
            SwitchListTile(
              title: const Text('Spoiler guard'),
              subtitle: const Text('Cover posts from pages you have not read'),
              value: settings.spoilerGuard,
              onChanged: (on) =>
                  cubit.save(settings.copyWith(spoilerGuard: on)),
            ),
            SwitchListTile(
              title: const Text('Reading plan reminders'),
              subtitle: const Text('Show missed steps in Activity'),
              value: settings.planNudges,
              onChanged: (on) => cubit.save(settings.copyWith(planNudges: on)),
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
        'Your journal, reading log and shelf are visible only to you.',
        'Club posts show the page you were on when you wrote them.',
        'Clubs see your name when you say yes to a meeting.',
        'Goals and reading preferences stay on this device.',
      ],
    );
  }
}
