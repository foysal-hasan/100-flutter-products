import 'package:skybound/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/flight.dart';
import '../../domain/status.dart';
import '../flyer_context.dart';
import '../pages/booking_page.dart';
import 'route_line.dart';

/// The soonest booked flight with its live status.
class NextFlightCard extends StatelessWidget {
  const NextFlightCard({super.key});

  @override
  Widget build(BuildContext context) {
    final flights = context.watch<FlightCubit>();
    final now = DateTime.now();
    (Booking, Leg, Flight, int)? next;
    for (final b in context.watch<BookingCubit>().items) {
      if (b.isCancelled) continue;
      for (final (i, leg) in b.legs.indexed) {
        final flight = flights.byId(leg.flightId);
        if (flight == null || flight.arrivalAt(leg.date).isBefore(now)) {
          continue;
        }
        if (next == null ||
            flight
                .departureAt(leg.date)
                .isBefore(next.$3.departureAt(next.$2.date))) {
          next = (b, leg, flight, i);
        }
      }
    }
    if (next == null) return const SizedBox.shrink();
    final (booking, leg, flight, index) = next;
    final status = FlightStatus.of(flight, leg.date, now);
    final isOpen = booking.checkIn(index, flight, now) == CheckInState.open;
    return AppCard(
      onTap: () => context.push<void>(BookingPage(bookingId: booking.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Next, ${Fmt.weekday(leg.date)}',
                  style: context.text.titleSmall,
                ),
              ),
              Pill(
                isOpen ? 'Check in now' : status.label,
                color: isOpen || status.delay > 0
                    ? const Color(0xFFD97706)
                    : const Color(0xFF16A34A),
              ),
            ],
          ),
          const SizedBox(height: 14),
          RouteLine(flight),
        ],
      ),
    );
  }
}
