import 'package:classmate/core/core.dart';

import '../cubits/settings_cubit.dart';
import 'terms_page.dart';

class PlannerSettingsPage extends StatelessWidget {
  const PlannerSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<PlannerSettingsCubit>().state;
    final cubit = context.read<PlannerSettingsCubit>();
    return SettingsPage(
      appName: 'ClassMate',
      privacy: const [
        'Your timetable, marks and attendance are visible only to you.',
        'ClassMate never shares data with your school.',
        'In this demo everything stays on this device.',
        'You can export or delete your data at any time.',
      ],
      sections: [
        SettingsSection(
          title: 'Planner',
          children: [
            ListTile(
              title: const Text('Terms and breaks'),
              leading: const Icon(Icons.date_range_outlined),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const TermsPage()),
            ),
            SwitchListTile(
              title: const Text('Week starts on Sunday'),
              value: settings.sundayFirst,
              onChanged: (v) => cubit.save(settings.copyWith(sundayFirst: v)),
            ),
            _Stepper(
              title: 'Remind me',
              value: '${settings.remindDays} days ahead',
              onLess: settings.remindDays > 1
                  ? () => cubit.save(
                      settings.copyWith(remindDays: settings.remindDays - 1),
                    )
                  : null,
              onMore: settings.remindDays < 14
                  ? () => cubit.save(
                      settings.copyWith(remindDays: settings.remindDays + 1),
                    )
                  : null,
            ),
          ],
        ),
        SettingsSection(
          title: 'Goals',
          children: [
            _Stepper(
              title: 'Minimum attendance',
              value: '${settings.minimumAttendance}%',
              onLess: settings.minimumAttendance > 50
                  ? () => cubit.save(
                      settings.copyWith(
                        minimumAttendance: settings.minimumAttendance - 5,
                      ),
                    )
                  : null,
              onMore: settings.minimumAttendance < 100
                  ? () => cubit.save(
                      settings.copyWith(
                        minimumAttendance: settings.minimumAttendance + 5,
                      ),
                    )
                  : null,
            ),
            _Stepper(
              title: 'Weekly study goal',
              value: '${settings.weeklyGoalHours} hours',
              onLess: settings.weeklyGoalHours > 1
                  ? () => cubit.save(
                      settings.copyWith(
                        weeklyGoalHours: settings.weeklyGoalHours - 1,
                      ),
                    )
                  : null,
              onMore: settings.weeklyGoalHours < 60
                  ? () => cubit.save(
                      settings.copyWith(
                        weeklyGoalHours: settings.weeklyGoalHours + 1,
                      ),
                    )
                  : null,
            ),
            _Stepper(
              title: 'Focus session',
              value: '${settings.focusMinutes} min',
              onLess: settings.focusMinutes > 5
                  ? () => cubit.save(
                      settings.copyWith(
                        focusMinutes: settings.focusMinutes - 5,
                      ),
                    )
                  : null,
              onMore: settings.focusMinutes < 120
                  ? () => cubit.save(
                      settings.copyWith(
                        focusMinutes: settings.focusMinutes + 5,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ],
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.title,
    required this.value,
    required this.onLess,
    required this.onMore,
  });

  final String title;
  final String value;
  final VoidCallback? onLess;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(title),
    subtitle: Text(value),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Decrease ${title.toLowerCase()}',
          onPressed: onLess,
          icon: const Icon(Icons.remove_rounded),
        ),
        IconButton(
          tooltip: 'Increase ${title.toLowerCase()}',
          onPressed: onMore,
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
  );
}
