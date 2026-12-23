import 'package:clinicly/core/core.dart';

import '../../domain/patient.dart';
import '../widgets/care_context.dart';
import '../widgets/fields.dart';
import 'patient_form_page.dart';

class PatientsPage extends StatelessWidget {
  const PatientsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Family and insurance')),
    bottomNavigationBar: BottomAction(
      label: 'Add a person',
      icon: Icons.person_add_alt_rounded,
      onPressed: () => context.push<void>(const PatientFormPage()),
    ),
    body: CollectionView<Patient>(
      builder: (context, patients) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        itemCount: patients.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (_, i) => _PatientCard(patient: patients[i]),
      ),
    ),
  );
}

class _PatientCard extends StatelessWidget {
  const _PatientCard({required this.patient});

  final Patient patient;

  @override
  Widget build(BuildContext context) {
    final name = context.patientName(patient.id);
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push<void>(PatientFormPage(patient: patient)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Avatar(name, size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: context.text.titleLarge),
                      Text(
                        '${patient.relation}, ${patient.ageOn(DateTime.now())} years',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.edit_outlined, size: 20),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              [
                'Allergies: ${patient.allergies.isEmpty ? 'none' : patient.allergies}',
                if (patient.conditions.isNotEmpty) patient.conditions,
              ].join('\n'),
              style: context.text.bodyMedium,
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: context.colors.primary.withValues(
              alpha: patient.plan == InsurancePlan.none ? 0.05 : 0.12,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 19,
                  color: context.colors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    patient.plan.label,
                    style: context.text.titleSmall,
                  ),
                ),
                Text(patient.memberId, style: context.text.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
