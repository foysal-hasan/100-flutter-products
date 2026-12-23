import 'package:clinicly/core/core.dart';

import '../../domain/appointment.dart';
import '../../domain/doctor.dart';
import '../pages/booking_page.dart';
import '../pages/record_page.dart';
import '../pages/review_sheet.dart';
import 'care_context.dart';
import 'layout.dart';

/// Records, review and follow-up of a finished or cancelled visit.
class PastVisitActions extends StatelessWidget {
  const PastVisitActions({
    super.key,
    required this.visit,
    required this.doctor,
  });

  final Appointment visit;
  final Doctor doctor;

  @override
  Widget build(BuildContext context) {
    final records = context.records.where((r) => r.appointmentId == visit.id);
    final review = context.reviews
        .where((r) => r.appointmentId == visit.id)
        .firstOrNull;
    final isCompleted = !visit.isCancelled;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final record in records) ...[
          const SizedBox(height: 10),
          RecordRow(record: record),
        ],
        if (isCompleted) ...[
          const SizedBox(height: 10),
          InfoRow(
            leading: const TintedIcon(
              Icons.star_rounded,
              color: Color(0xFFF5A524),
            ),
            title: review == null ? 'Review this visit' : 'Your review',
            subtitle: review == null
                ? 'Help other patients choose'
                : '${review.rating} stars. ${review.text}',
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.sheet<void>(
              (_) => ReviewSheet(visit: visit, existing: review),
            ),
          ),
        ],
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => context.push<void>(
            BookingPage(
              doctorId: doctor.id,
              patientId: visit.patientId,
              type: isCompleted ? VisitType.followUp : visit.type,
            ),
          ),
          child: Text(isCompleted ? 'Book a follow-up' : 'Book again'),
        ),
      ],
    );
  }
}
