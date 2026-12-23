import 'package:clinicly/core/core.dart';

import '../../domain/appointment.dart';
import '../../domain/doctor.dart';
import '../../domain/patient.dart';
import '../widgets/care_context.dart';
import '../widgets/fields.dart';
import '../widgets/layout.dart';
import '../widgets/portrait.dart';
import '../widgets/review_tile.dart';
import '../widgets/visit_card.dart';
import 'booking_page.dart';
import 'chat_page.dart';
import 'clinic_page.dart';
import 'reviews_page.dart';

class DoctorPage extends StatelessWidget {
  const DoctorPage({super.key, required this.doctorId});

  final String doctorId;

  @override
  Widget build(BuildContext context) {
    final doctor = context.doctor(doctorId);
    if (doctor == null) return const Scaffold();
    final reviews = context.reviews
        .where((r) => r.doctorId == doctorId)
        .toList();
    final rating = ratingOf(doctor, reviews);
    final patientId = context.prefs.patientId;
    final next = context.finder.next(doctor, patientId: patientId);
    final plan = context.patient(patientId)?.plan ?? InsurancePlan.none;
    final clinic = context.clinicOf(doctor);
    final visits = context.appointments
        .where((a) => a.doctorId == doctorId)
        .toList();
    final now = DateTime.now();
    final hasSeen = visits.any((v) => v.statusAt(now) == VisitStatus.completed);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Message',
            onPressed: () => visits.isEmpty
                ? context.toast('You can write after booking a visit')
                : context.push<void>(ChatPage(doctorId: doctor.id)),
            icon: const Icon(Icons.chat_bubble_outline_rounded),
          ),
          IconButton(
            tooltip: doctor.isSaved ? 'Remove from saved' : 'Save doctor',
            onPressed: () => context.read<CollectionCubit<Doctor>>().update(
              doctor.withSaved(isSaved: !doctor.isSaved),
            ),
            icon: Icon(
              doctor.isSaved
                  ? Icons.favorite_rounded
                  : Icons.favorite_outline_rounded,
              color: context.colors.tertiary,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      bottomNavigationBar: BottomAction(
        label: next == null ? 'Fully booked for three weeks' : 'Book a visit',
        onPressed: next == null
            ? null
            : () => context.push<void>(BookingPage(doctorId: doctor.id)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        children: [
          Row(
            children: [
              Portrait(doctor: doctor, size: 104),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(doctor.name, style: context.text.headlineSmall),
                    const SizedBox(height: 4),
                    Pill(
                      doctor.specialty.label,
                      icon: specialtyIcon(doctor.specialty),
                      color: specialtyColor(doctor.specialty),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          AppCard(
            child: MetricGrid(
              metrics: [
                Metric(
                  label: '${rating.count} reviews',
                  value: rating.rating.toStringAsFixed(1),
                ),
                Metric(label: 'Years', value: '${doctor.years}'),
                Metric(
                  label: 'Consultation',
                  value: Fmt.money(doctor.fee, decimals: 0),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(doctor.bio, style: context.text.bodyLarge),
          const SizedBox(height: 16),
          _Facts(doctor: doctor, plan: plan, next: next),
          if (clinic != null) ...[
            const SizedBox(height: 12),
            InfoRow(
              leading: const TintedIcon(Icons.place_outlined),
              title: clinic.name,
              subtitle: clinic.address,
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(ClinicPage(clinicId: clinic.id)),
            ),
          ],
          const SectionHeader('Hours'),
          _Hours(hours: doctor.hours),
          if (hasSeen) ...[
            const SectionHeader('Your visits'),
            for (final visit
                in visits..sort((a, b) => b.start.compareTo(a.start)))
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: VisitCard(visit: visit),
              ),
          ],
          SectionHeader(
            'Reviews',
            actionLabel: reviews.length > 2 ? 'See all' : null,
            onAction: () =>
                context.push<void>(ReviewsPage(doctorId: doctor.id)),
          ),
          for (final review
              in (reviews..sort((a, b) => b.at.compareTo(a.at))).take(2))
            ReviewTile(review: review),
        ],
      ),
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts({required this.doctor, required this.plan, required this.next});

  final Doctor doctor;
  final InsurancePlan plan;
  final DateTime? next;

  @override
  Widget build(BuildContext context) {
    final accepts = doctor.accepts(plan);
    return Column(
      spacing: 10,
      children: [
        for (final (icon, text, good) in [
          if (next != null)
            (
              Icons.event_available_rounded,
              'Next free: ${friendlyTime(next!)}',
              true,
            ),
          (
            accepts ? Icons.verified_user_outlined : Icons.info_outline_rounded,
            plan == InsurancePlan.none
                ? 'You have no insurance on file'
                : accepts
                ? '${plan.label} pays ${Fmt.percent(plan.coverage)}'
                : 'Does not bill ${plan.label}',
            accepts,
          ),
          (
            Icons.videocam_outlined,
            doctor.offersVideo
                ? 'Clinic and video visits'
                : 'Clinic visits only',
            doctor.offersVideo,
          ),
          (
            Icons.translate_rounded,
            'Speaks ${doctor.languages.join(', ')}',
            true,
          ),
        ])
          Row(
            children: [
              Icon(
                icon,
                size: 21,
                color: good
                    ? context.colors.primary
                    : context.colors.onSurfaceVariant,
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(text, style: context.text.bodyLarge)),
            ],
          ),
      ],
    );
  }
}

class _Hours extends StatelessWidget {
  const _Hours({required this.hours});

  final List<WorkingBlock> hours;

  static const _names = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  String _clock(int minutes) => Fmt.time(DateTime(2000, 1, 1, 0, minutes));

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().weekday;
    return AppCard(
      child: Column(
        spacing: 9,
        children: [
          for (var day = 1; day <= 7; day++)
            Row(
              children: [
                Expanded(
                  child: Text(
                    _names[day - 1],
                    style: day == today
                        ? context.text.titleSmall?.copyWith(
                            color: context.colors.primary,
                          )
                        : context.text.bodyMedium,
                  ),
                ),
                Text(
                  hours.any((b) => b.weekday == day)
                      ? hours
                            .where((b) => b.weekday == day)
                            .map((b) => '${_clock(b.from)}-${_clock(b.to)}')
                            .join(', ')
                      : 'Closed',
                  style: context.text.bodyMedium?.copyWith(
                    color: day == today
                        ? context.colors.primary
                        : context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
