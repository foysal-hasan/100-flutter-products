import 'package:clinicly/core/core.dart';

import '../../domain/appointment.dart';
import '../pages/visit_page.dart';
import 'care_context.dart';
import 'portrait.dart';

class VisitCard extends StatelessWidget {
  const VisitCard({super.key, required this.visit});

  final Appointment visit;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final doctor = context.doctor(visit.doctorId);
    final status = visit.statusAt(now);
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.push<void>(VisitPage(visitId: visit.id)),
      child: Row(
        children: [
          if (doctor != null) Portrait(doctor: doctor, size: 60),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  friendlyTime(visit.start),
                  style: context.text.labelLarge?.copyWith(
                    color: status == VisitStatus.upcoming
                        ? context.colors.primary
                        : context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  doctor?.name ?? 'Doctor',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                Text(
                  '${visit.reason}, for ${context.patientName(visit.patientId)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (status == VisitStatus.cancelled)
            Pill('Cancelled', color: context.colors.error)
          else if (visit.canCheckIn(now))
            Pill('Check in', color: context.colors.tertiary)
          else if (visit.mode == VisitMode.video)
            Icon(Icons.videocam_outlined, color: context.colors.primary)
          else
            const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
