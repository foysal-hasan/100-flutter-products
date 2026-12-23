import 'package:meetly/core/core.dart';

import '../cubits/prefs_cubit.dart';
import '../meeting_context.dart';
import 'templates_page.dart';

/// Core settings page with Meetly's own preferences.
class MeetlySettingsPage extends StatelessWidget {
  const MeetlySettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final cubit = context.read<PrefsCubit>();
    return SettingsPage(
      appName: 'Meetly',
      sections: [
        SettingsSection(
          title: 'Meetings',
          children: [
            ListTile(
              title: const Text('Agenda templates'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const TemplatesPage()),
            ),
            _Choice<int>(
              title: 'Default length',
              value: prefs.defaultMinutes,
              options: {
                for (final m in const [15, 25, 30, 45, 50, 60])
                  m: minutesLabel(m),
              },
              onChanged: cubit.setDefaultMinutes,
            ),
            _Choice<int>(
              title: 'Ask for an agenda',
              value: prefs.agendaHours,
              options: const {
                4: '4 hours before',
                24: '1 day before',
                48: '2 days before',
                0: 'Never',
              },
              onChanged: cubit.setAgendaHours,
            ),
            _Choice<int>(
              title: 'Actions are due in',
              value: prefs.dueDays,
              options: const {
                2: '2 days',
                3: '3 days',
                7: '1 week',
                14: '2 weeks',
              },
              onChanged: cubit.setDueDays,
            ),
          ],
        ),
        SettingsSection(
          title: 'Cost of time',
          children: [
            SwitchListTile(
              title: const Text('Show what meetings cost'),
              value: prefs.showCost,
              onChanged: cubit.setShowCost,
            ),
            if (prefs.showCost)
              _Choice<int>(
                title: 'One person, one hour',
                value: prefs.hourlyCost,
                options: {
                  for (final c in const [30, 45, 60, 80, 100, 150]) c: '\$$c',
                },
                onChanged: cubit.setHourlyCost,
              ),
          ],
        ),
      ],
      privacy: const [
        'Your meetings, notes and people stay on this device while the demo '
            'backend is active.',
        'Nobody is invited or notified. Minutes are copied, never sent.',
        'Meetly does not record audio.',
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
