import 'package:timesheet_pro/core/core.dart';

import '../../domain/time_entry.dart';
import '../cubits/prefs_cubit.dart';
import '../work_context.dart';

/// Core settings page with Timesheet Pro's own preferences.
class TimesheetSettingsPage extends StatelessWidget {
  const TimesheetSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final cubit = context.read<PrefsCubit>();
    return SettingsPage(
      appName: 'Timesheet Pro',
      sections: [
        SettingsSection(
          title: 'Working time',
          children: [
            _Choice<int>(
              title: 'Weekly target',
              value: prefs.weeklyTarget,
              options: {
                for (final h in const [10, 20, 25, 30, 35, 37, 40, 45])
                  h: '$h hours',
              },
              onChanged: cubit.setWeeklyTarget,
            ),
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
            _Choice<int>(
              title: 'Day starts at',
              value: prefs.workStart,
              options: {
                for (var h = 6; h <= 11; h++)
                  h: '${h.toString().padLeft(2, '0')}:00',
              },
              onChanged: cubit.setWorkStart,
            ),
          ],
        ),
        SettingsSection(
          title: 'Billing',
          children: [
            _Choice<String>(
              title: 'Currency',
              value: prefs.currency,
              options: {for (final c in WorkPrefs.currencies) c: c.trim()},
              onChanged: cubit.setCurrency,
            ),
            _Choice<Rounding>(
              title: 'Round billable time',
              value: prefs.rounding,
              options: {for (final r in Rounding.values) r: r.label},
              onChanged: cubit.setRounding,
            ),
            _Choice<int>(
              title: 'Default tax',
              value: prefs.taxPercent,
              options: {
                for (final t in const [0, 5, 7, 10, 19, 20, 21, 25]) t: '$t%',
              },
              onChanged: cubit.setTaxPercent,
            ),
          ],
        ),
      ],
      privacy: const [
        'Your time, clients and invoices stay on this device while the demo '
            'backend is active.',
        'Invoices are never sent to anyone. You copy and send them yourself.',
        'Timesheet Pro does not take screenshots or watch your activity.',
      ],
    );
  }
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
