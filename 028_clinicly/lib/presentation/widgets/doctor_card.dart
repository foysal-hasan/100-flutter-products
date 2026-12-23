import 'package:clinicly/core/core.dart';

import '../../domain/doctor.dart';
import '../pages/doctor_page.dart';
import 'care_context.dart';
import 'portrait.dart';

class DoctorCard extends StatelessWidget {
  const DoctorCard({super.key, required this.doctor, required this.nextSlot});

  final Doctor doctor;
  final DateTime? nextSlot;

  @override
  Widget build(BuildContext context) {
    final rating = ratingOf(doctor, context.reviews);
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    final slot = nextSlot;
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.push<void>(DoctorPage(doctorId: doctor.id)),
      child: Column(
        children: [
          Row(
            children: [
              Portrait(doctor: doctor, size: 68),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctor.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium,
                    ),
                    Text(
                      '${doctor.specialty.label}, ${context.clinicOf(doctor)?.name ?? ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 17,
                          color: Color(0xFFF5A524),
                        ),
                        Text(
                          ' ${rating.rating.toStringAsFixed(1)}',
                          style: context.text.labelLarge,
                        ),
                        Text(' (${rating.count})', style: muted),
                        if (doctor.offersVideo) ...[
                          const SizedBox(width: 10),
                          Icon(
                            Icons.videocam_outlined,
                            size: 17,
                            color: context.colors.primary,
                          ),
                        ],
                        const Spacer(),
                        Text(
                          Fmt.money(doctor.fee, decimals: 0),
                          style: context.text.titleSmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.event_available_rounded,
                size: 17,
                color: slot == null
                    ? context.colors.onSurfaceVariant
                    : context.colors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  slot == null
                      ? 'Fully booked for three weeks'
                      : 'Next: ${friendlyTime(slot)}',
                  style: context.text.labelLarge?.copyWith(
                    color: slot == null
                        ? context.colors.onSurfaceVariant
                        : context.colors.primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
