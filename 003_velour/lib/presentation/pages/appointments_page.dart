import 'package:velour/core/core.dart';

import '../../domain/appointment.dart';
import '../widgets/house_widgets.dart';
import 'appointment_page.dart';
import 'booking_page.dart';

class AppointmentsPage extends StatelessWidget {
  const AppointmentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final all = context.watch<CollectionCubit<Appointment>>().items;
    final upcoming = all.where((a) => a.isUpcoming(now)).toList()
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    final past = all.where((a) => !a.isUpcoming(now)).toList()
      ..sort((a, b) => b.startsAt.compareTo(a.startsAt));
    final stylists = context.watch<CollectionCubit<Stylist>>().items;
    return Scaffold(
      appBar: AppBar(title: const Text('Styling')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          if (upcoming.isNotEmpty) const ChapterTitle('Coming up'),
          for (final appointment in upcoming) _AppointmentRow(appointment),
          const ChapterTitle('Our stylists'),
          for (final stylist in stylists)
            InkWell(
              onTap: () =>
                  context.push<void>(BookingPage(stylistId: stylist.id)),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 14,
                  children: [
                    Avatar(
                      stylist.name,
                      size: 56,
                      color: const Color(0xFF6B5A40),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(stylist.name, style: context.text.titleMedium),
                          Text(
                            '${stylist.speciality}. ${stylist.languages}.',
                            style: context.text.bodyMedium?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(stylist.bio, style: context.text.bodyMedium),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (past.isNotEmpty) const ChapterTitle('Earlier'),
          for (final appointment in past) _AppointmentRow(appointment),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: () => context.push<void>(const BookingPage()),
          child: const Text('Book an appointment'),
        ),
      ),
    );
  }
}

class _AppointmentRow extends StatelessWidget {
  const _AppointmentRow(this.appointment);

  final Appointment appointment;

  @override
  Widget build(BuildContext context) {
    final stylist = context.watch<CollectionCubit<Stylist>>().byId(
      appointment.stylistId,
    );
    return OptionRow(
      title:
          '${Fmt.weekday(appointment.startsAt)}, '
          '${Fmt.time(appointment.startsAt)}',
      detail:
          '${appointment.isCancelled ? 'Cancelled: ' : ''}'
          '${appointment.service.label} with ${stylist?.name ?? 'a stylist'}, '
          '${appointment.place.label.toLowerCase()}',
      isSelected: false,
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () =>
          context.push<void>(AppointmentPage(appointmentId: appointment.id)),
    );
  }
}
