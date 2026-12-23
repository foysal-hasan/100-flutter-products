import 'package:velour/core/core.dart';

import '../../domain/appointment.dart';
import '../../domain/look.dart';
import '../widgets/house_widgets.dart';
import '../widgets/look_card.dart';
import 'booking_page.dart';

class AppointmentPage extends StatelessWidget {
  const AppointmentPage({super.key, required this.appointmentId});

  final String appointmentId;

  Future<void> _cancel(BuildContext context, Appointment appointment) async {
    final appointments = context.read<CollectionCubit<Appointment>>();
    final isSure = await context.confirm(
      title: 'Cancel this appointment?',
      message: 'The time is offered to someone else right away.',
      action: 'Cancel it',
    );
    if (!isSure) return;
    final isDone = await appointments.update(
      appointment.cancelled(DateTime.now()),
    );
    if (isDone && context.mounted) context.toast('Appointment cancelled');
  }

  @override
  Widget build(BuildContext context) {
    final appointment = context.watch<CollectionCubit<Appointment>>().byId(
      appointmentId,
    );
    if (appointment == null) return Scaffold(appBar: AppBar());
    final now = DateTime.now();
    final stylist = context.watch<CollectionCubit<Stylist>>().byId(
      appointment.stylistId,
    );
    final look = context.watch<CollectionCubit<Look>>().byId(
      appointment.lookId ?? '',
    );
    final canChange = appointment.canChange(now);
    return Scaffold(
      appBar: AppBar(title: Text(appointment.service.label)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(
            Fmt.pattern('EEEE d MMMM', appointment.startsAt),
            style: context.text.headlineMedium,
          ),
          Text(
            '${Fmt.time(appointment.startsAt)} to '
            '${Fmt.time(appointment.endsAt)}'
            '${appointment.isCancelled ? ', cancelled' : ''}',
            style: context.text.titleMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const ChapterTitle('Where'),
          Text(appointment.place.label, style: context.text.titleSmall),
          Text(appointment.place.detail, style: context.text.bodyLarge),
          if (stylist != null) ...[
            const ChapterTitle('With'),
            Text(stylist.name, style: context.text.titleSmall),
            Text(stylist.bio, style: context.text.bodyLarge),
          ],
          if (appointment.note.isNotEmpty) ...[
            const ChapterTitle('Your note'),
            Text(appointment.note, style: context.text.bodyLarge),
          ],
          if (look != null) ...[
            const ChapterTitle('Look to discuss'),
            SizedBox(
              height: 250,
              child: Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(width: 168, child: LookCard(look)),
              ),
            ),
          ],
          if (appointment.isUpcoming(now)) ...[
            const SizedBox(height: Gap.xl),
            Text(
              canChange
                  ? 'Changes are free until '
                        '${Fmt.weekday(appointment.startsAt.subtract(Appointment.changeNotice))}'
                        ', ${Fmt.time(appointment.startsAt)}.'
                  : 'Less than a day to go. Please call the salon to change '
                        'it.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: canChange
          ? SafeArea(
              minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                spacing: Gap.md,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _cancel(context, appointment),
                      child: const Text('Cancel'),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => context.push<void>(
                        BookingPage(existing: appointment),
                      ),
                      child: const Text('Reschedule'),
                    ),
                  ),
                ],
              ),
            )
          : null,
    );
  }
}
