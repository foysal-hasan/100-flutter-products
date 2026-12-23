import 'package:flutter/services.dart';
import 'package:clinicly/core/core.dart';

import '../widgets/care_context.dart';
import '../widgets/clinic_map.dart';
import '../widgets/doctor_card.dart';

class ClinicPage extends StatelessWidget {
  const ClinicPage({super.key, required this.clinicId});

  final String clinicId;

  @override
  Widget build(BuildContext context) {
    final clinic = context.clinics.where((c) => c.id == clinicId).firstOrNull;
    if (clinic == null) return const Scaffold();
    final doctors = context.doctors
        .where((d) => d.clinicId == clinicId)
        .toList();
    final finder = context.finder;
    final patientId = context.prefs.patientId;
    return Scaffold(
      appBar: AppBar(title: Text(clinic.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          SizedBox(height: 170, child: ClinicMap(seed: clinic.id.hashCode)),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                for (final (icon, value) in [
                  (Icons.place_outlined, clinic.address),
                  (Icons.phone_outlined, clinic.phone),
                ])
                  ListTile(
                    leading: Icon(icon, color: context.colors.primary),
                    title: Text(value),
                    trailing: const Icon(Icons.copy_rounded, size: 18),
                    onTap: () async {
                      await Clipboard.setData(ClipboardData(text: value));
                      if (context.mounted) context.toast('$value copied');
                    },
                  ),
                ListTile(
                  leading: Icon(
                    Icons.directions_outlined,
                    color: context.colors.primary,
                  ),
                  title: Text(clinic.access),
                ),
              ],
            ),
          ),
          const SectionHeader('Doctors here'),
          for (final doctor in doctors)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DoctorCard(
                doctor: doctor,
                nextSlot: finder.next(doctor, patientId: patientId),
              ),
            ),
        ],
      ),
    );
  }
}
