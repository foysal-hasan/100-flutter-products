import 'currency.dart';
import 'expense.dart';
import 'trip.dart';

/// Lifetime numbers over finished and running trips, in one [currency].
class TravelStats {
  TravelStats({
    required List<Trip> trips,
    required this.expenses,
    required this.currency,
    required DateTime now,
  }) : taken = trips.where((t) => t.phase(now) != TripPhase.upcoming).toList()
         ..sort((a, b) => a.start.compareTo(b.start));

  final List<Trip> taken;
  final List<Expense> expenses;
  final String currency;

  Set<String> get countries => {for (final t in taken) t.country};
  int get daysAway => taken.fold(0, (sum, t) => sum + t.days);

  double _convert(Trip trip, int cents) =>
      cents / 100 * Currencies.rate(trip.currency, currency);

  double spentOn(Trip trip) =>
      _convert(trip, Ledger.of(trip, expenses).totalCents);

  double get totalSpent => taken.fold(0, (sum, t) => sum + spentOn(t));
  double get perDay => daysAway == 0 ? 0 : totalSpent / daysAway;

  double spentOnKind(ActivityKind kind) => taken.fold(
    0,
    (sum, t) => sum + _convert(t, Ledger.of(t, expenses).categoryCents(kind)),
  );

  /// Days away per calendar month (January first) of [year]. A trip that spans
  /// two months counts in both.
  List<int> daysPerMonth(int year) {
    final months = List.filled(12, 0);
    for (final trip in taken) {
      for (var day = 0; day < trip.days; day++) {
        final date = trip.dateOf(day);
        if (date.year == year) months[date.month - 1]++;
      }
    }
    return months;
  }

  Trip? get longest =>
      taken.isEmpty ? null : taken.reduce((a, b) => b.days > a.days ? b : a);

  Trip? get priciest => taken.isEmpty
      ? null
      : taken.reduce(
          (a, b) => spentOn(b) / b.days > spentOn(a) / a.days ? b : a,
        );
}
