import 'package:clinicly/core/core.dart';

import '../../domain/doctor.dart';
import '../pages/doctor_page.dart';
import '../pages/find_page.dart';
import 'care_context.dart';
import 'portrait.dart';

class SpecialtyGrid extends StatelessWidget {
  const SpecialtyGrid({super.key});

  @override
  Widget build(BuildContext context) => GridView(
    shrinkWrap: true,
    padding: EdgeInsets.zero,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 3,
      mainAxisExtent: 96,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
    ),
    children: [
      for (final specialty in Specialty.values)
        AppCard(
          padding: const EdgeInsets.all(10),
          onTap: () => context.push<void>(FindPage(specialty: specialty)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              Icon(
                specialtyIcon(specialty),
                size: 30,
                color: specialtyColor(specialty),
              ),
              Text(
                specialty.label,
                maxLines: 1,
                style: context.text.labelLarge,
              ),
            ],
          ),
        ),
    ],
  );
}

class SavedDoctorCard extends StatelessWidget {
  const SavedDoctorCard({super.key, required this.doctor});

  final Doctor doctor;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 148,
    child: AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => context.push<void>(DoctorPage(doctorId: doctor.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Portrait(doctor: doctor, size: 56),
          const SizedBox(height: 10),
          Text(
            doctor.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleSmall,
          ),
          Text(
            doctor.specialty.label,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
  );
}
