import 'package:medimate/core/core.dart';

import '../cubits/prefs_cubit.dart';
import '../widgets/fields.dart';
import '../widgets/med_context.dart';
import 'people_page.dart';

class MedSettingsPage extends StatelessWidget {
  const MedSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final cubit = context.read<PrefsCubit>();
    return SettingsPage(
      appName: 'MediMate',
      privacy: const [
        'MediMate records what you enter. It does not give medical advice.',
        'Medication, doses and measurements are visible to your account only.',
        'Summaries leave the app only when you copy them.',
      ],
      sections: [
        SettingsSection(
          title: 'Reminders and stock',
          children: [
            SliderTile(
              title: 'A dose is late after',
              value: prefs.graceMinutes.toDouble(),
              min: 15,
              max: 180,
              step: 15,
              label: '${prefs.graceMinutes} min',
              onChanged: (v) => cubit.setGrace(v.round()),
            ),
            SliderTile(
              title: 'Warn about refills at',
              value: prefs.refillDays.toDouble(),
              min: 1,
              max: 21,
              step: 1,
              label: '${prefs.refillDays} days left',
              onChanged: (v) => cubit.setRefillDays(v.round()),
            ),
            SwitchListTile(
              title: const Text('24-hour clock'),
              value: prefs.use24Hours,
              onChanged: (on) => cubit.setUse24Hours(enabled: on),
            ),
          ],
        ),
        SettingsSection(
          title: 'Family',
          children: [
            ListTile(
              leading: const Icon(Icons.group_outlined),
              title: const Text('People you look after'),
              trailing: Text('${context.people.length}'),
              onTap: () => context.push<void>(const PeoplePage()),
            ),
          ],
        ),
      ],
    );
  }
}
