import 'package:wanderly/core/core.dart';

import '../domain/alerts.dart';
import '../domain/booking.dart';
import '../domain/currency.dart';
import '../domain/destination.dart';
import '../domain/expense.dart';
import '../domain/trip.dart';
import 'cubits/preferences_cubit.dart';

typedef TripCubit = CollectionCubit<Trip>;
typedef BookingCubit = CollectionCubit<Booking>;
typedef ExpenseCubit = CollectionCubit<Expense>;
typedef DestinationCubit = CollectionCubit<Destination>;

String money(num amount, String currency, {bool exact = false}) {
  final c = Currencies.of(currency);
  return Fmt.money(amount, symbol: c.symbol, decimals: exact ? c.decimals : 0);
}

String cents(int value, String currency, {bool exact = true}) =>
    money(value / 100, currency, exact: exact);

String travellerName(Trip trip, String id) => id == Trip.me
    ? 'You'
    : trip.companions.where((c) => c.id == id).firstOrNull?.name ??
          'Former traveller';

/// Use cases that touch more than one collection.
extension TravelActions on BuildContext {
  Trip? watchTrip(String id) => select((TripCubit c) => c.byId(id));

  List<Booking> watchBookings() => watch<BookingCubit>().items;

  Ledger watchLedger(Trip trip) => Ledger.of(trip, watch<ExpenseCubit>().items);

  List<Alert> watchAlerts() {
    final prefs = watch<PreferencesCubit>().state;
    return alertsFor(
      trips: watch<TripCubit>().items,
      bookings: watch<BookingCubit>().items,
      expenses: watch<ExpenseCubit>().items,
      now: DateTime.now(),
      reminderDays: prefs.reminderDays,
      passportExpiry: prefs.passportExpiry,
    );
  }

  /// Applies [change] to the latest version of the trip.
  Future<void> updateTrip(String id, Trip Function(Trip trip) change) async {
    final cubit = read<TripCubit>();
    final trip = cubit.byId(id);
    if (trip != null) await cubit.update(change(trip));
  }

  /// Shows [message] with an Undo action that stays valid after navigation.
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

  Future<void> removeActivity(String tripId, Activity activity) async {
    final cubit = read<TripCubit>();
    final trip = cubit.byId(tripId);
    if (trip == null) return;
    undoable('${activity.title} removed', () async {
      final latest = cubit.byId(tripId);
      if (latest != null) await cubit.update(latest.withActivity(activity));
    });
    await cubit.update(trip.withoutActivity(activity.id));
  }

  Future<void> removeExpense(Expense expense) async {
    final cubit = read<ExpenseCubit>();
    undoable('${expense.title} deleted', () => cubit.add(expense));
    await cubit.remove(expense.id);
  }

  /// Deletes the trip with everything attached to it.
  Future<void> removeTrip(Trip trip) async {
    final trips = read<TripCubit>();
    final bookings = read<BookingCubit>();
    final expenses = read<ExpenseCubit>();
    final ownBookings = bookings.items.where((b) => b.tripId == trip.id);
    final ownExpenses = expenses.items.where((e) => e.tripId == trip.id);
    final lost = (ownBookings.toList(), ownExpenses.toList());
    undoable('${trip.title} deleted', () async {
      await trips.add(trip);
      for (final b in lost.$1) {
        await bookings.add(b);
      }
      for (final e in lost.$2) {
        await expenses.add(e);
      }
    });
    if (!await trips.remove(trip.id)) return;
    for (final b in lost.$1) {
      await bookings.remove(b.id);
    }
    for (final e in lost.$2) {
      await expenses.remove(e.id);
    }
  }

  /// Marks the booking paid and records the matching expense, or undoes both.
  Future<void> setPaid(Booking booking, Trip trip, {required bool paid}) async {
    final expenses = read<ExpenseCubit>();
    if (!await read<BookingCubit>().update(booking.copyWith(paid: paid))) {
      return;
    }
    if (paid) {
      await expenses.add(booking.toExpense(trip, DateTime.now()));
    } else if (expenses.byId(booking.expenseId) != null) {
      await expenses.remove(booking.expenseId);
    }
  }

  /// Cancels the booking. Inside the free window its expense is refunded;
  /// afterwards the money stays spent.
  Future<void> cancelBooking(Booking booking) async {
    final refund = booking.isRefundable(DateTime.now());
    final expenses = read<ExpenseCubit>();
    final done = await read<BookingCubit>().update(
      booking.copyWith(cancelled: true, paid: refund ? false : null),
    );
    if (done && refund && expenses.byId(booking.expenseId) != null) {
      await expenses.remove(booking.expenseId);
    }
  }
}
