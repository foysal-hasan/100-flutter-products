import 'package:skybound/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/fares.dart';
import '../../domain/flight.dart';
import '../../domain/seats.dart';
import '../cubits/preferences_cubit.dart';
import '../flyer_context.dart';
import '../widgets/flight_card.dart';
import '../widgets/rows.dart';
import 'fare_calendar_page.dart';

/// Moves one leg to another day or flight on the same route.
class ChangePage extends StatefulWidget {
  const ChangePage({super.key, required this.bookingId, required this.leg});

  final String bookingId;
  final int leg;

  @override
  State<ChangePage> createState() => _ChangePageState();
}

class _ChangePageState extends State<ChangePage> {
  DateTime? _date;

  /// Legs stay in order: the way out cannot pass the way back.
  bool _keepsOrder(Booking booking, DateTime date) =>
      (widget.leg == 0 || !date.isBefore(booking.legs[widget.leg - 1].date)) &&
      (widget.leg == booking.legs.length - 1 ||
          !date.isAfter(booking.legs[widget.leg + 1].date));

  Future<void> _pickDate(Booking booking, Flight flight, DateTime date) async {
    final picked = await context.push<DateTime>(
      FareCalendarPage(
        from: flight.from,
        to: flight.to,
        cabin: booking.cabin,
        selected: date,
      ),
    );
    if (picked == null || !mounted) return;
    if (!_keepsOrder(booking, picked)) {
      context.toast('That day does not fit with your other flight');
      return;
    }
    setState(() => _date = picked);
  }

  Future<void> _confirm(
    Booking booking,
    Flight flight,
    DateTime date,
    int cost,
  ) async {
    final cubit = context.read<BookingCubit>();
    final seats = SeatMap.suggest(
      cabin: booking.cabin,
      count: booking.seated.length,
      preference: context.read<PreferencesCubit>().state.seat,
      isTaken: (s) =>
          context.isSeatTaken(flight.id, date, s, ignore: booking.id),
    );
    if (seats.isEmpty) {
      context.toast('This flight is full. Choose another one.');
      return;
    }
    final confirmed = await context.confirm(
      title: 'Move to ${Fmt.weekday(date)}?',
      message:
          '${flight.number} at ${clockOf(flight.departs)}, '
          'seats ${seats.join(', ')}. '
          '${cost == 0 ? 'No extra cost.' : 'You pay ${dollars(cost)}.'}',
      action: 'Change flight',
    );
    if (!confirmed) return;
    final done = await cubit.update(
      booking
          .withLeg(
            widget.leg,
            Leg(flightId: flight.id, date: date, seats: seats),
          )
          .copyWith(total: booking.total + cost),
    );
    if (!done || !mounted) return;
    context
      ..toast('Your flight was changed')
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final booking = context.watchBooking(widget.bookingId);
    final leg = booking?.legs[widget.leg];
    final current = leg == null ? null : context.watchFlight(leg.flightId);
    if (booking == null || leg == null || current == null) {
      return const Scaffold();
    }
    final date = _date ?? leg.date;
    final today = DateTime.now();
    int fare(Flight f, DateTime day) => fareOn(
      f,
      day,
      today: today,
      cabin: booking.cabin,
      family: booking.family,
    );
    final options = findFlights(
      context.watch<FlightCubit>().items,
      from: current.from,
      to: current.to,
      sort: FlightSort.earliest,
    ).where((f) => f.id != current.id || !date.isSameDay(leg.date)).toList();
    return Scaffold(
      appBar: AppBar(title: Text('Change ${current.from} to ${current.to}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          AppCard(
            child: Column(
              children: [
                ValueRow(
                  'Booked now',
                  '${Fmt.weekday(leg.date)}, ${clockOf(current.departs)}',
                ),
                ValueRow(
                  'Change fee',
                  booking.family.changeFee == 0
                      ? 'Free'
                      : '${dollars(booking.family.changeFee ?? 0)} each',
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          PickerTile(
            icon: Icons.calendar_today_rounded,
            label: 'New date',
            value: Fmt.pattern('EEEE, d MMMM', date),
            onTap: () => _pickDate(booking, current, date),
            trailing: const Icon(Icons.edit_outlined, size: 18),
          ),
          const SectionHeader('Flights that day'),
          for (final option in options)
            Builder(
              builder: (context) {
                final cost =
                    changeCost(
                      family: booking.family,
                      passengers: booking.passengers,
                      oldFare: fare(current, leg.date),
                      newFare: fare(option, date),
                    ) ??
                    0;
                return FlightCard(
                  flight: option,
                  price: cost == 0 ? 'Free' : '+${dollars(cost)}',
                  onTap: () => _confirm(booking, option, date, cost),
                );
              },
            ),
          Text(
            'Seats are assigned again after a change. Lower fares are not paid '
            'back.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
