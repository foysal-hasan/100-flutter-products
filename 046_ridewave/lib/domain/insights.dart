import 'pricing.dart';
import 'ride.dart';

/// Aggregates over ride history. All money is in cents.
class RideInsights {
  RideInsights(this.rides, this.now);

  final List<Ride> rides;
  final DateTime now;

  late final List<Ride> month = rides
      .where((r) => r.date.year == now.year && r.date.month == now.month)
      .toList();

  int get spent => month.fold(0, (sum, r) => sum + r.total);
  int get trips => month.where((r) => r.isCompleted).length;
  double get km =>
      month.where((r) => r.isCompleted).fold(0, (sum, r) => sum + r.km);
  int get saved => month.fold(0, (sum, r) => sum + r.fare.discount);

  /// Spend for the last [count] months, oldest first.
  List<(DateTime, int)> monthly(int count) => [
    for (var i = count - 1; i >= 0; i--)
      (
        DateTime(now.year, now.month - i),
        monthlySpend(rides, DateTime(now.year, now.month - i)),
      ),
  ];

  Map<RideType, int> get byType {
    final totals = <RideType, int>{};
    for (final ride in month) {
      totals.update(
        ride.type,
        (sum) => sum + ride.total,
        ifAbsent: () => ride.total,
      );
    }
    return totals;
  }

  /// Most visited destinations with their trip counts.
  List<(Ride, int)> topDestinations(int count) {
    final groups = <String, List<Ride>>{};
    for (final ride in rides.where((r) => r.isCompleted)) {
      groups.putIfAbsent(ride.destination.name, () => []).add(ride);
    }
    final sorted = groups.values.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    return [
      for (final group in sorted.take(count)) (group.first, group.length),
    ];
  }

  /// Spend projected to the end of the month at the current daily pace.
  int get projected {
    final days = DateTime(now.year, now.month + 1, 0).day;
    return (spent / now.day * days).round();
  }
}

/// Business trips of [month] as CSV with a total row.
String expenseCsv(Iterable<Ride> rides, DateTime month) {
  String cell(String value) => value.contains(RegExp('[",\n]'))
      ? '"${value.replaceAll('"', '""')}"'
      : value;
  String amount(int value) => (value / 100).toStringAsFixed(2);
  final rows = businessRides(rides, month);
  return [
    'Date,From,To,Type,Kilometres,Fare,Tip,Total',
    for (final r in rows)
      [
        r.date.toIso8601String().substring(0, 10),
        cell(r.pickup.name),
        cell(r.destination.name),
        r.type.label,
        r.km.toStringAsFixed(1),
        amount(r.fare.total),
        amount(r.tip),
        amount(r.total),
      ].join(','),
    'Total,,,,,,,${amount(rows.fold(0, (sum, r) => sum + r.total))}',
  ].join('\n');
}

List<Ride> businessRides(Iterable<Ride> rides, DateTime month) =>
    rides
        .where(
          (r) =>
              r.business &&
              r.date.year == month.year &&
              r.date.month == month.month,
        )
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
