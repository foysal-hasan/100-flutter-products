import 'package:skybound/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/flight.dart';
import '../flyer_context.dart';
import '../widgets/leg_card.dart';
import '../widgets/rows.dart';
import 'change_page.dart';

class BookingPage extends StatelessWidget {
  const BookingPage({super.key, required this.bookingId});

  final String bookingId;

  Future<void> _cancel(
    BuildContext context,
    Booking booking,
    int refund,
  ) async {
    final cubit = context.read<BookingCubit>();
    final confirmed = await context.confirm(
      title: 'Cancel this booking?',
      message: refund == 0
          ? 'The ${booking.family.label} fare is not refundable now. You get '
                'nothing back.'
          : 'You get ${dollars(refund)} of ${dollars(booking.total)} back'
                '${booking.milesUsed > 0 ? ' and your miles return' : ''}.',
      action: 'Cancel booking',
    );
    if (!confirmed) return;
    final done = await cubit.update(booking.copyWith(refund: refund));
    if (done && context.mounted) context.toast('Booking cancelled');
  }

  @override
  Widget build(BuildContext context) {
    final booking = context.watchBooking(bookingId);
    final flights = context.watch<FlightCubit>();
    if (booking == null || flights.items.isEmpty) return const Scaffold();
    Flight flightOf(Leg leg) => flights.byId(leg.flightId)!;
    final now = DateTime.now();
    final departure = flightOf(
      booking.legs.first,
    ).departureAt(booking.legs.first.date);
    final canCancel = !booking.isCancelled && now.isBefore(departure);
    final refund = booking.refundAt(now, departure);
    return Scaffold(
      appBar: AppBar(title: Text('Booking ${booking.id}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Text(
            flightOf(booking.legs.first).destination.city,
            style: context.text.headlineMedium,
          ),
          Text(
            '${plural(booking.passengers.length, 'traveller')}, '
            '${booking.cabin.label} ${booking.family.label}',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          if (booking.isCancelled)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                color: context.colors.error.withValues(alpha: 0.08),
                child: Text(
                  booking.refund == 0
                      ? 'Cancelled without a refund'
                      : 'Cancelled, ${dollars(booking.refund!)} refunded',
                  style: context.text.titleSmall?.copyWith(
                    color: context.colors.error,
                  ),
                ),
              ),
            ),
          for (final (i, leg) in booking.legs.indexed)
            LegCard(booking: booking, index: i, flight: flightOf(leg)),
          const SectionHeader('Travellers'),
          AppCard(
            child: Column(
              children: [
                for (final p in booking.passengers)
                  ValueRow(p.name, p.type.label),
              ],
            ),
          ),
          const SectionHeader('Payment'),
          AppCard(
            child: Column(
              children: [
                ValueRow('Booked', Fmt.date(booking.bookedAt)),
                if (booking.bags > 0)
                  ValueRow('Extra bags', '${booking.bags} per flight'),
                if (booking.hasPriority)
                  const ValueRow('Priority boarding', 'Included'),
                if (booking.milesUsed > 0)
                  ValueRow('Miles used', Fmt.number(booking.milesUsed)),
                ValueRow('Paid', dollars(booking.total), isStrong: true),
              ],
            ),
          ),
          if (canCancel) ...[
            const SectionHeader('Change of plans'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final (i, leg) in booking.legs.indexed)
                    if (now.isBefore(flightOf(leg).departureAt(leg.date))) ...[
                      ListTile(
                        enabled:
                            booking.family.changeFee != null &&
                            !leg.isCheckedIn,
                        leading: const Icon(Icons.edit_calendar_outlined),
                        title: Text(
                          'Change ${flightOf(leg).from} to ${flightOf(leg).to}',
                        ),
                        subtitle: Text(
                          leg.isCheckedIn
                              ? 'Closed after check-in'
                              : switch (booking.family.changeFee) {
                                  null => 'Not possible with Light',
                                  0 => 'Free, plus any fare difference',
                                  final fee =>
                                    '${dollars(fee)} each, plus any fare '
                                        'difference',
                                },
                        ),
                        onTap: () => context.push<void>(
                          ChangePage(bookingId: booking.id, leg: i),
                        ),
                      ),
                      const Divider(indent: 16),
                    ],
                  ListTile(
                    leading: const Icon(Icons.cancel_outlined),
                    title: const Text('Cancel booking'),
                    subtitle: Text(
                      refund == 0
                          ? 'No refund with this fare'
                          : '${dollars(refund)} back',
                    ),
                    textColor: context.colors.error,
                    iconColor: context.colors.error,
                    onTap: () => _cancel(context, booking, refund),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
