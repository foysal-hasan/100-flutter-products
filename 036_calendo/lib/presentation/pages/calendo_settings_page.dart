import 'package:calendo/core/core.dart';

import '../calendar_context.dart';
import '../cubits/prefs_cubit.dart';

/// Core settings page with Calendo's own preferences.
class CalendoSettingsPage extends StatelessWidget {
  const CalendoSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final cubit = context.read<PrefsCubit>();
    return SettingsPage(
      appName: 'Calendo',
      sections: [
        SettingsSection(
          title: 'Calendar view',
          children: [
            _Choice<int>(
              title: 'Week starts on',
              value: prefs.weekStart,
              options: const {
                DateTime.monday: 'Monday',
                DateTime.saturday: 'Saturday',
                DateTime.sunday: 'Sunday',
              },
              onChanged: cubit.setWeekStart,
            ),
            SwitchListTile(
              title: const Text('24-hour time'),
              value: prefs.use24h,
              onChanged: cubit.setUse24h,
            ),
            SwitchListTile(
              title: const Text('Hide declined events'),
              value: prefs.hideDeclined,
              onChanged: cubit.setHideDeclined,
            ),
          ],
        ),
        SettingsSection(
          title: 'New events',
          children: [
            _Choice<int>(
              title: 'Default length',
              value: prefs.defaultMinutes,
              options: {
                for (final m in const [15, 30, 45, 60, 90, 120])
                  m: minutesLabel(m),
              },
              onChanged: cubit.setDefaultMinutes,
            ),
            _Choice<int>(
              title: 'Default reminder',
              value: prefs.defaultReminder ?? -1,
              options: const {
                -1: 'None',
                0: 'At the start',
                5: '5 min before',
                10: '10 min before',
                30: '30 min before',
                60: '1 h before',
                1440: '1 day before',
              },
              onChanged: (m) => cubit.setDefaultReminder(m < 0 ? null : m),
            ),
          ],
        ),
        SettingsSection(
          title: 'Working hours',
          children: [
            _Choice<int>(
              title: 'From',
              value: prefs.workStart,
              options: _hours(5, prefs.workEnd - 1, prefs.use24h),
              onChanged: (h) => cubit.setWorkHours(h, prefs.workEnd),
            ),
            _Choice<int>(
              title: 'Until',
              value: prefs.workEnd,
              options: _hours(prefs.workStart + 1, 23, prefs.use24h),
              onChanged: (h) => cubit.setWorkHours(prefs.workStart, h),
            ),
          ],
        ),
      ],
      privacy: const [
        'Your events, contacts and templates stay on this device while the '
            'demo backend is active.',
        'Guests are never contacted. Invitations and replies are simulated.',
        'Exports go to your clipboard and nowhere else.',
        'Calendo has no analytics, advertising or tracking.',
      ],
    );
  }

  static Map<int, String> _hours(int from, int to, bool use24h) => {
    for (var h = from; h <= to; h++)
      h: formatClock(DateTime(2000, 1, 1, h), use24h: use24h),
  };
}

class _Choice<T> extends StatelessWidget {
  const _Choice({
    required this.title,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String title;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(title),
    trailing: DropdownButtonHideUnderline(
      child: DropdownButton<T>(
        value: value,
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.primary,
          fontWeight: FontWeight.w600,
        ),
        items: [
          for (final MapEntry(key: option, value: label) in options.entries)
            DropdownMenuItem(value: option, child: Text(label)),
        ],
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    ),
  );
}
