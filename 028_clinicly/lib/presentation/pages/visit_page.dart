import 'package:flutter/services.dart';
import 'package:clinicly/core/core.dart';

import '../../domain/appointment.dart';
import '../../domain/billing.dart';
import '../../domain/doctor.dart';
import '../../domain/patient.dart';
import '../cubits/visit_actions.dart';
import '../widgets/care_context.dart';
import '../widgets/layout.dart';
import '../widgets/past_visit_actions.dart';
import '../widgets/portrait.dart';
import 'bills_page.dart';
import 'booking_page.dart';
import 'check_in_page.dart';
import 'clinic_page.dart';
import 'doctor_page.dart';

class VisitPage extends StatelessWidget {
  const VisitPage({super.key, required this.visitId});

  final String visitId;

  @override
  Widget build(BuildContext context) {
    final visit = context.appointments
        .where((a) => a.id == visitId)
        .firstOrNull;
    final doctor = visit == null ? null : context.doctor(visit.doctorId);
    if (visit == null || doctor == null) return const Scaffold();
    final now = DateTime.now();
    final status = visit.statusAt(now);
    final clinic = context.clinicOf(doctor);
    final bills = context.bills.where((b) => b.appointmentId == visit.id);
    return Scaffold(
      appBar: AppBar(title: Text(visit.type.label)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Pill(
              visit.isCheckedIn && status == VisitStatus.upcoming
                  ? 'Checked in'
                  : status.label,
              color: switch (status) {
                VisitStatus.upcoming => context.colors.primary,
                VisitStatus.completed => context.colors.onSurfaceVariant,
                VisitStatus.cancelled => context.colors.error,
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            Fmt.pattern('EEEE, d MMMM', visit.start),
            style: context.text.headlineSmall,
          ),
          Text(
            '${Fmt.time(visit.start)} to ${Fmt.time(visit.end)}',
            style: context.text.titleMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          InfoRow(
            leading: Portrait(doctor: doctor, size: 56),
            title: doctor.name,
            subtitle: doctor.specialty.label,
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push<void>(DoctorPage(doctorId: doctor.id)),
          ),
          const SizedBox(height: 10),
          if (visit.mode == VisitMode.video)
            const _VideoRow()
          else if (clinic != null)
            InfoRow(
              leading: const TintedIcon(Icons.place_outlined),
              title: clinic.name,
              subtitle: clinic.address,
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(ClinicPage(clinicId: clinic.id)),
            ),
          const SizedBox(height: 10),
          _Details(visit: visit),
          if (status == VisitStatus.upcoming)
            _UpcomingActions(visit: visit, doctor: doctor)
          else
            PastVisitActions(visit: visit, doctor: doctor),
          for (final Bill bill in bills) ...[
            const SizedBox(height: 10),
            BillRow(bill: bill),
          ],
        ],
      ),
    );
  }
}

class _VideoRow extends StatelessWidget {
  const _VideoRow();

  static const _link = 'https://video.clinicly.example/room';

  @override
  Widget build(BuildContext context) => InfoRow(
    leading: const TintedIcon(Icons.videocam_outlined),
    title: 'Video visit',
    subtitle: 'Open the link on any device five minutes early',
    trailing: const Icon(Icons.copy_rounded, size: 20),
    onTap: () async {
      await Clipboard.setData(const ClipboardData(text: _link));
      if (context.mounted) context.toast('Join link copied');
    },
  );
}

class _Details extends StatelessWidget {
  const _Details({required this.visit});

  final Appointment visit;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      spacing: 12,
      children: [
        for (final (label, value) in [
          ('Patient', context.patientName(visit.patientId)),
          ('Reason', visit.reason),
          if (visit.intake?.isNotEmpty ?? false) ('Check-in', visit.intake!),
        ])
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 84,
                child: Text(
                  label,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
              Expanded(child: Text(value, style: context.text.titleSmall)),
            ],
          ),
      ],
    ),
  );
}

class _UpcomingActions extends StatelessWidget {
  const _UpcomingActions({required this.visit, required this.doctor});

  final Appointment visit;
  final Doctor doctor;

  Future<void> _cancel(BuildContext context) async {
    final fee = cancellationFee(visit, doctor, DateTime.now());
    final actions = VisitActions(context);
    final confirmed = await context.confirm(
      title: 'Cancel this visit?',
      message: fee == 0
          ? 'It is free of charge. Your time goes to another patient.'
          : 'The visit is less than 24 hours away, so ${Fmt.money(fee)} is due.',
      action: 'Cancel visit',
    );
    if (!confirmed) return;
    final saved = await actions.cancel(visit, doctor);
    if (saved && context.mounted) context.toast('Visit cancelled');
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final plan = context.patient(visit.patientId)?.plan ?? InsurancePlan.none;
    final earlier = visit.canReschedule(now)
        ? context.finder.earlierThan(visit, doctor)
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        CostCard(cost: estimateCost(doctor, visit.type, plan), plan: plan),
        const SizedBox(height: 14),
        if (visit.canCheckIn(now)) ...[
          FilledButton.icon(
            onPressed: () => context.push<void>(CheckInPage(visit: visit)),
            icon: const Icon(Icons.how_to_reg_outlined),
            label: const Text('Check in online'),
          ),
          const SizedBox(height: 10),
        ],
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Look for an earlier time'),
                subtitle: Text(
                  earlier == null
                      ? 'Nothing earlier right now'
                      : 'Free: ${friendlyTime(earlier)}',
                ),
                value: visit.wantsEarlier,
                onChanged: (on) => context
                    .read<CollectionCubit<Appointment>>()
                    .update(visit.copyWith(wantsEarlier: on)),
              ),
              if (visit.wantsEarlier && earlier != null)
                ListTile(
                  leading: const Icon(Icons.bolt_rounded),
                  title: const Text('Take this time'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push<void>(
                    BookingPage(
                      doctorId: doctor.id,
                      moving: visit,
                      suggested: earlier,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.colors.error,
                ),
                onPressed: visit.canCancel(now) ? () => _cancel(context) : null,
                child: const Text('Cancel'),
              ),
            ),
            Expanded(
              child: OutlinedButton(
                onPressed: visit.canReschedule(now)
                    ? () => context.push<void>(
                        BookingPage(doctorId: doctor.id, moving: visit),
                      )
                    : null,
                child: const Text('Move'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
