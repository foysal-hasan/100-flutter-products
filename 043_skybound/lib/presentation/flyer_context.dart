import 'dart:math' as math;

import 'package:skybound/core/core.dart';

import '../domain/booking.dart';
import '../domain/fares.dart';
import '../domain/flight.dart';
import '../domain/miles.dart';
import '../domain/notices.dart';
import '../domain/seats.dart';
import '../domain/traveller.dart';

typedef FlightCubit = CollectionCubit<Flight>;
typedef BookingCubit = CollectionCubit<Booking>;
typedef TravellerCubit = CollectionCubit<Traveller>;
typedef WatchCubit = CollectionCubit<FareWatch>;

String dollars(int amount) => Fmt.money(amount, decimals: 0);
String clockOf(int minutes) =>
    Fmt.time(DateTime(2000, 1, 1, 0, minutes % 1440));
String durationOf(int minutes) => '${minutes ~/ 60}h ${minutes % 60}m';
String plural(int count, String noun) => '$count $noun${count == 1 ? '' : 's'}';

String shiftLabel(Flight f) => f.dayShift == 0
    ? ''
    : f.dayShift > 0
    ? ' +${f.dayShift}'
    : ' ${f.dayShift}';

/// Six characters without look-alikes, as airlines print them.
String newReference() {
  const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final random = math.Random();
  return List.generate(
    6,
    (_) => alphabet[random.nextInt(alphabet.length)],
  ).join();
}

extension FlyerActions on BuildContext {
  Flight? watchFlight(String id) => select((FlightCubit c) => c.byId(id));

  Booking? watchBooking(String id) => select((BookingCubit c) => c.byId(id));

  MilesAccount watchMiles() => MilesAccount.of(
    watch<BookingCubit>().items,
    watch<FlightCubit>().byId,
    DateTime.now(),
  );

  List<Notice> watchNotices() => noticesFor(
    bookings: watch<BookingCubit>().items,
    flights: watch<FlightCubit>().items,
    watches: watch<WatchCubit>().items,
    travellers: watch<TravellerCubit>().items,
    now: DateTime.now(),
  );

  /// Whether a seat is sold to a stranger or already held by one of the user's
  /// own bookings. [ignore] skips the booking being edited.
  bool isSeatTaken(
    String flightId,
    DateTime date,
    String seat, {
    String? ignore,
  }) =>
      read<BookingCubit>().items.any(
        (b) =>
            b.id != ignore &&
            !b.isCancelled &&
            b.legs.any(
              (l) =>
                  l.flightId == flightId &&
                  l.date.isSameDay(date) &&
                  l.seats.contains(seat),
            ),
      ) ||
      SeatMap.isSold(flightId, date, seat);

  void undoable(String message, Future<void> Function() undo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 4),
            persist: false,
            action: SnackBarAction(label: 'Undo', onPressed: undo),
          ),
        );
}
