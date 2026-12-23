import 'package:skybound/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/flight.dart';
import '../../domain/status.dart';
import '../flyer_context.dart';
import '../pages/pass_page.dart';
import '../pages/status_page.dart';
import 'flight_card.dart';
import 'route_line.dart';
import 'rows.dart';

/// One flight of a booking with its status, seats and check-in.
class LegCard extends StatelessWidget {
  const LegCard({
    super.key,
    required this.booking,
    required this.index,
    required this.flight,
  });

  final Booking booking;
  final int index;
  final Flight flight;

  Leg get _leg => booking.legs[index];

  /// First passenger whose document does not allow travel, with the reason.
  String? _documentBlock(BuildContext context) {
    final saved = context.read<TravellerCubit>();
    for (final p in booking.passengers) {
      final person = saved.byId(p.travellerId);
      if (person == null) continue;
      if (person.passport.isEmpty || person.passportExpiry == null) {
        return 'Add the passport of ${person.name} first';
      }
      if (person.passportExpiry!.isBefore(_leg.date)) {
        return 'The passport of ${person.name} is expired';
      }
    }
    return null;
  }

  Future<void> _checkIn(BuildContext context) async {
    final block = _documentBlock(context);
    if (block != null) {
      context.toast(block);
      return;
    }
    final done = await context.read<BookingCubit>().update(
      booking.withLeg(index, _leg.copyWith(isCheckedIn: true)),
    );
    if (done && context.mounted) _openPass(context);
  }

  void _openPass(BuildContext context) =>
      context.push<void>(PassPage(bookingId: booking.id, leg: index));

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final status = FlightStatus.of(flight, _leg.date, now);
    final isLanded = status.phase == FlightPhase.landed;
    final opens = flight
        .departureAt(_leg.date)
        .subtract(Booking.checkInOpens)
        .toLocal();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AirlineMark(flight, size: 30),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${Fmt.weekday(_leg.date)}, ${flight.number}',
                    style: context.text.titleSmall,
                  ),
                ),
                if (!booking.isCancelled)
                  Pill(
                    status.label,
                    color: status.delay > 0 && !isLanded
                        ? const Color(0xFFD97706)
                        : const Color(0xFF16A34A),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            RouteLine(flight),
            const SizedBox(height: 14),
            ValueRow(
              'Seats',
              _leg.seats.isEmpty ? 'At check-in' : _leg.seats.join(', '),
            ),
            if (!booking.isCancelled && !isLanded) ...[
              ValueRow(
                'Terminal and gate',
                '${status.terminal}, ${status.gate}',
              ),
              const SizedBox(height: 10),
              switch (booking.checkIn(index, flight, now)) {
                CheckInState.open => FilledButton(
                  onPressed: () => _checkIn(context),
                  child: const Text('Check in'),
                ),
                CheckInState.done => FilledButton.icon(
                  onPressed: () => _openPass(context),
                  icon: const Icon(Icons.qr_code_rounded),
                  label: const Text('Boarding pass'),
                ),
                CheckInState.early => OutlinedButton(
                  onPressed: null,
                  child: Text('Check-in opens ${Fmt.weekday(opens)}'),
                ),
                CheckInState.closed => const OutlinedButton(
                  onPressed: null,
                  child: Text('Check-in is closed'),
                ),
              },
            ],
            if (!booking.isCancelled)
              TextButton(
                onPressed: () => context.push<void>(
                  StatusPage(flightId: flight.id, date: _leg.date),
                ),
                child: const Text('Flight status'),
              ),
          ],
        ),
      ),
    );
  }
}
