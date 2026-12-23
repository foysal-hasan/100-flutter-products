import 'package:taskflow/core/core.dart';

import '../../domain/planning.dart';
import '../cubits/planner_cubit.dart';
import 'alerts_page.dart';

class PlannerSettingsPage extends StatelessWidget {
  const PlannerSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PlannerCubit>();
    final settings = cubit.state;
    return SettingsPage(
      appName: 'TaskFlow',
      privacy: const [
        'Tasks, comments and projects are stored for your account only.',
        'Notifications are worked out on this device from your own tasks.',
        'TaskFlow contains no advertising or analytics trackers.',
        'Export or delete everything from Settings at any time.',
      ],
      sections: [
        SettingsSection(
          title: 'Planning',
          children: [
            _StepperRow(
              title: 'Daily capacity',
              subtitle: '${formatMinutes(settings.capacity)} of planned work',
              value: settings.capacity ~/ 30,
              min: 2,
              max: 24,
              onChanged: (v) => cubit.save(settings.copyWith(capacity: v * 30)),
            ),
            _StepperRow(
              title: 'Daily goal',
              subtitle: '${settings.goal} completed to keep a streak',
              value: settings.goal,
              min: 1,
              max: 20,
              onChanged: (v) => cubit.save(settings.copyWith(goal: v)),
            ),
            SwitchListTile(
              title: const Text('Week starts on Monday'),
              subtitle: const Text('Used by the calendar and "next week"'),
              value: settings.weekStartsMonday,
              onChanged: (v) =>
                  cubit.save(settings.copyWith(weekStartsMonday: v)),
            ),
            SwitchListTile(
              title: const Text('New tasks are due today'),
              subtitle: const Text('Otherwise they start without a date'),
              value: settings.newTasksToday,
              onChanged: (v) => cubit.save(settings.copyWith(newTasksToday: v)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Notifications',
          children: [
            for (final kind in AlertKind.values)
              SwitchListTile(
                secondary: Icon(kind.icon, color: kind.color),
                title: Text(kind.label),
                value: !settings.mutedKinds.contains(kind),
                onChanged: (on) => cubit.toggleAlerts(kind, enabled: on),
              ),
          ],
        ),
      ],
    );
  }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(title),
    subtitle: Text(subtitle),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Decrease ${title.toLowerCase()}',
          onPressed: value > min ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove_circle_outline_rounded),
        ),
        IconButton(
          tooltip: 'Increase ${title.toLowerCase()}',
          onPressed: value < max ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add_circle_outline_rounded),
        ),
      ],
    ),
  );
}
