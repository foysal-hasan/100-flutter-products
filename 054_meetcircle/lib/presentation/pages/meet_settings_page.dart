import 'package:meetcircle/core/core.dart';

import '../cubits/meet_settings_cubit.dart';
import '../safety/safety_page.dart';

/// Core settings plus planning preferences.
class MeetSettingsPage extends StatelessWidget {
  const MeetSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<MeetSettingsCubit>();
    final settings = cubit.state;
    return SettingsPage(
      appName: 'MeetCircle',
      privacy: const [
        'Events, circles and preferences are stored on this device by the '
            'built-in demo backend.',
        'Your location is never read. Distances start from the neighbourhood '
            'in your profile.',
        'Hosts see your name, your answer and how many guests you bring.',
        'Nobody is told when you block or report them.',
      ],
      sections: [
        SettingsSection(
          title: 'Planning',
          children: [
            ListTile(
              title: const Text('Remind me'),
              trailing: DropdownButton<Duration>(
                value: settings.reminderLead,
                underline: const SizedBox.shrink(),
                items: [
                  for (final (label, lead) in reminderLeads)
                    DropdownMenuItem(value: lead, child: Text(label)),
                ],
                onChanged: (v) => cubit.setReminderLead(v!),
              ),
            ),
            SwitchListTile(
              title: const Text('Warn about clashes'),
              subtitle: const Text('When two events overlap'),
              value: settings.warnsAboutClashes,
              onChanged: (on) => cubit.setWarnsAboutClashes(on: on),
            ),
            SwitchListTile(
              title: const Text('Week starts on Monday'),
              value: settings.startsOnMonday,
              onChanged: (on) => cubit.setStartsOnMonday(on: on),
            ),
            ListTile(
              title: const Text('Distances'),
              trailing: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: true, label: Text('km')),
                  ButtonSegment(value: false, label: Text('mi')),
                ],
                selected: {settings.isMetric},
                onSelectionChanged: (s) => cubit.setMetric(on: s.first),
              ),
            ),
          ],
        ),
        SettingsSection(
          title: 'Safety',
          children: [
            ListTile(
              leading: const Icon(Icons.shield_outlined),
              title: const Text('Blocked, muted and reports'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const SafetyPage()),
            ),
          ],
        ),
      ],
    );
  }
}
