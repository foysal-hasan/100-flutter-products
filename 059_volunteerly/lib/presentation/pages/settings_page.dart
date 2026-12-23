import 'package:volunteerly/core/core.dart';

import '../../domain/matching.dart';
import '../cubits/settings_cubit.dart';
import '../field_scope.dart';
import 'profile_page.dart';
import 'restricted_page.dart';

class VolunteerSettingsPage extends StatelessWidget {
  const VolunteerSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<SettingsCubit>();
    final settings = cubit.state;
    final field = context.watchField();
    final restricted = field.members.where((m) => field.isQuiet(m.id)).length;
    return SettingsPage(
      appName: 'Volunteerly',
      sections: [
        SettingsSection(
          title: 'Volunteering',
          children: [
            ListTile(
              title: const Text('Goal for the year'),
              trailing: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: settings.yearGoal,
                  borderRadius: BorderRadius.circular(16),
                  items: [
                    for (final h in const [10, 20, 40, 60, 100, 200])
                      DropdownMenuItem(value: h, child: Text('$h hours')),
                  ],
                  onChanged: (h) => cubit.save(settings.copyWith(yearGoal: h)),
                ),
              ),
            ),
            ListTile(
              title: const Text('Sort activities by'),
              trailing: DropdownButtonHideUnderline(
                child: DropdownButton<OpportunitySort>(
                  value: settings.defaultSort,
                  borderRadius: BorderRadius.circular(16),
                  items: [
                    for (final s in OpportunitySort.values)
                      DropdownMenuItem(value: s, child: Text(s.label)),
                  ],
                  onChanged: (s) =>
                      cubit.save(settings.copyWith(defaultSort: s)),
                ),
              ),
            ),
            ListTile(
              title: const Text('Causes, skills and free time'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const ProfilePage()),
            ),
          ],
        ),
        SettingsSection(
          title: 'Crew',
          children: [
            SwitchListTile(
              title: const Text('Share finished shifts'),
              subtitle: const Text('Your crew sees the activity and hours'),
              value: settings.shareWithCrew,
              onChanged: (on) =>
                  cubit.save(settings.copyWith(shareWithCrew: on)),
            ),
            SwitchListTile(
              title: const Text('Crew news in the inbox'),
              value: settings.crewNews,
              onChanged: (on) => cubit.save(settings.copyWith(crewNews: on)),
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
        'Groups see your name and the shifts you book with them.',
        'Your crew sees finished shifts only while sharing is on.',
        'Skills and free time are used to rank activities and are not shown to others.',
        'Reliability is visible only to you.',
      ],
    );
  }
}
