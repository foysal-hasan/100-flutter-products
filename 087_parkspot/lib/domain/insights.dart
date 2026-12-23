import 'session.dart';

/// Totals for finished sessions of one period.
class ParkingInsights {
  const ParkingInsights({
    required this.visits,
    required this.spentCents,
    required this.passSavingsCents,
    required this.parked,
    required this.centsByLot,
    required this.visitsByWeekday,
  });

  factory ParkingInsights.of(Iterable<ParkingSession> sessions) {
    final done = sessions.where((s) => !s.isActive).toList();
    final byLot = <String, int>{};
    final byWeekday = List.filled(7, 0);
    var spent = 0;
    var saved = 0;
    var parked = Duration.zero;
    for (final session in done) {
      final price = session.priceAt(session.end!);
      spent += price;
      parked += session.durationAt(session.end!);
      byLot.update(session.lotName, (v) => v + price, ifAbsent: () => price);
      byWeekday[session.start.weekday - 1]++;
      if (session.hasPass) saved += session.withoutPass;
    }
    final lots = byLot.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return ParkingInsights(
      visits: done.length,
      spentCents: spent,
      passSavingsCents: saved,
      parked: parked,
      centsByLot: Map.fromEntries(lots),
      visitsByWeekday: byWeekday,
    );
  }

  final int visits;
  final int spentCents;

  /// What pass-covered visits would have cost.
  final int passSavingsCents;
  final Duration parked;

  /// Largest first.
  final Map<String, int> centsByLot;

  /// Monday first.
  final List<int> visitsByWeekday;

  Duration get averageStay => visits == 0 ? Duration.zero : parked ~/ visits;

  /// ISO weekday with most visits, or null without visits.
  int? get busiestWeekday {
    if (visits == 0) return null;
    var best = 0;
    for (var i = 1; i < 7; i++) {
      if (visitsByWeekday[i] > visitsByWeekday[best]) best = i;
    }
    return best + 1;
  }
}

/// Spend per calendar month, oldest first, ending with the month of [now].
List<(DateTime, int)> monthlySpend(
  Iterable<ParkingSession> sessions,
  DateTime now, {
  int months = 6,
}) => [
  for (var back = months - 1; back >= 0; back--)
    (
      DateTime(now.year, now.month - back),
      sessions
          .where(
            (s) =>
                !s.isActive &&
                DateTime(s.start.year, s.start.month) ==
                    DateTime(now.year, now.month - back),
          )
          .fold(0, (sum, s) => sum + s.priceAt(s.end!)),
    ),
];
