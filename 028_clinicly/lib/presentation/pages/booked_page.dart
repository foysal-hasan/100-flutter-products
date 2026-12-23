import 'package:flutter/services.dart';
import 'package:clinicly/core/core.dart';

import '../../domain/appointment.dart';
import '../widgets/care_context.dart';
import '../widgets/layout.dart';
import 'visit_page.dart';

/// Confirmation after booking or moving a visit.
class BookedPage extends StatelessWidget {
  const BookedPage({super.key, required this.visitId, required this.isMoved});

  final String visitId;
  final bool isMoved;

  @override
  Widget build(BuildContext context) {
    final visit = context.appointments
        .where((a) => a.id == visitId)
        .firstOrNull;
    if (visit == null) return const Scaffold();
    final doctor = context.doctor(visit.doctorId);
    final clinic = doctor == null ? null : context.clinicOf(doctor);
    final place = visit.mode == VisitMode.video
        ? 'Video visit'
        : clinic?.name ?? '';
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 44,
                  backgroundColor: context.colors.primary,
                  child: Icon(
                    Icons.check_rounded,
                    size: 52,
                    color: context.colors.onPrimary,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  isMoved ? 'Visit moved' : 'You are booked',
                  style: context.text.headlineMedium,
                ),
                const SizedBox(height: 20),
                AppCard(
                  child: Column(
                    spacing: 14,
                    children: [
                      for (final (icon, text) in [
                        (
                          Icons.event_rounded,
                          '${Fmt.pattern('EEEE, d MMMM', visit.start)} at ${Fmt.time(visit.start)}',
                        ),
                        (Icons.person_outline_rounded, doctor?.name ?? ''),
                        (
                          visit.mode == VisitMode.video
                              ? Icons.videocam_outlined
                              : Icons.place_outlined,
                          place,
                        ),
                        (
                          Icons.group_outlined,
                          'For ${context.patientName(visit.patientId)}, ${visit.type.minutes} minutes',
                        ),
                      ])
                        Row(
                          children: [
                            TintedIcon(icon, size: 38),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(text, style: context.text.titleSmall),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                  onPressed: () =>
                      Navigator.of(context).pushAndRemoveUntil<void>(
                        MaterialPageRoute(
                          builder: (_) => VisitPage(visitId: visit.id),
                        ),
                        (route) => route.isFirst,
                      ),
                  child: const Text('See visit'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(
                        text:
                            '${doctor?.name}, ${Fmt.weekday(visit.start)} ${Fmt.time(visit.start)}, $place',
                      ),
                    );
                    if (context.mounted) context.toast('Details copied');
                  },
                  child: const Text('Copy details'),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.of(context).popUntil((r) => r.isFirst),
                  child: const Text('Done'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
