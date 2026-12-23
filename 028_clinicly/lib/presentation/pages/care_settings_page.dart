import 'package:clinicly/core/core.dart';

import '../cubits/prefs_cubit.dart';
import '../widgets/care_context.dart';
import '../widgets/fields.dart';
import 'patients_page.dart';

class CareSettingsPage extends StatelessWidget {
  const CareSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final cubit = context.read<PrefsCubit>();
    return SettingsPage(
      appName: 'Clinicly',
      privacy: const [
        'Medical details are shared only with the doctors you book.',
        'Reviews show your first name and initial, never the reason for a visit.',
        'Records are displayed as issued. Clinicly does not interpret them.',
      ],
      sections: [
        SettingsSection(
          title: 'Booking',
          children: [
            ListTile(
              title: const Text('Usually book for'),
              trailing: DropdownButton<String>(
                value: context.patients.any((p) => p.id == prefs.patientId)
                    ? prefs.patientId
                    : null,
                underline: const SizedBox(),
                items: [
                  for (final patient in context.patients)
                    DropdownMenuItem(
                      value: patient.id,
                      child: Text(context.patientName(patient.id)),
                    ),
                ],
                onChanged: (id) => cubit.setPatient(id ?? prefs.patientId),
              ),
            ),
            SwitchListTile(
              title: const Text('Start with doctors my plan covers'),
              value: prefs.onlyInsured,
              onChanged: (on) => cubit.setOnlyInsured(enabled: on),
            ),
            SliderTile(
              title: 'Remind me before a visit',
              value: prefs.reminderHours.toDouble(),
              min: 12,
              max: 96,
              step: 12,
              label: '${prefs.reminderHours} hours',
              onChanged: (v) => cubit.setReminderHours(v.round()),
            ),
            ListTile(
              leading: const Icon(Icons.group_outlined),
              title: const Text('Family and insurance'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const PatientsPage()),
            ),
          ],
        ),
      ],
    );
  }
}
