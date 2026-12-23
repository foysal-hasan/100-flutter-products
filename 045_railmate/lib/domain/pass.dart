import 'package:railmate/core/core.dart';

enum PassKind {
  week('7 days', 7, 8),
  month('30 days', 30, 28),
  quarter('90 days', 90, 76);

  const PassKind(this.label, this.days, this.trips);

  final String label;
  final int days;

  /// Price expressed in single off-peak fares.
  final int trips;
}

/// Unlimited standard travel between two stations, both ways.
class RailPass extends Entity {
  const RailPass({
    required this.id,
    required this.from,
    required this.to,
    required this.kind,
    required this.start,
    required this.cents,
  });

  @override
  final String id;
  final String from;
  final String to;
  final PassKind kind;
  final DateTime start;
  final int cents;

  /// Last valid day.
  DateTime get end =>
      DateTime(start.year, start.month, start.day + kind.days - 1);

  bool connects(String a, String b) =>
      (from == a && to == b) || (from == b && to == a);

  bool isValidOn(DateTime date) =>
      !date.dateOnly.isBefore(start) && !date.dateOnly.isAfter(end);

  bool covers(String a, String b, DateTime date) =>
      connects(a, b) && isValidOn(date);

  int daysLeft(DateTime now) => DateTime.utc(
    end.year,
    end.month,
    end.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;

  bool isExpired(DateTime now) => daysLeft(now) < 0;

  @override
  List<Object?> get props => [id, from, to, kind, start, cents];
}

int passCents(PassKind kind, int singleFare) => singleFare * kind.trips;

/// Trips after which [kind] is cheaper than single tickets.
int breakEvenTrips(PassKind kind) => kind.trips + 1;

/// First day a new pass can start without paying twice for the same route.
DateTime earliestStart(
  List<RailPass> passes,
  String from,
  String to,
  DateTime now,
) {
  var start = now.dateOnly;
  for (final p in passes) {
    if (!p.connects(from, to) || p.end.isBefore(start)) continue;
    start = DateTime(p.end.year, p.end.month, p.end.day + 1);
  }
  return start;
}
