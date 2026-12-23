import 'fares.dart';
import 'live.dart';
import 'network.dart';
import 'ticket.dart';

/// Numbers over finished trips.
class TravelInsights {
  TravelInsights({
    required List<RailTicket> tickets,
    required List<Train> trains,
    required List<Station> stations,
    required DateTime now,
  }) {
    final byId = {for (final t in trains) t.id: t};
    final places = {for (final s in stations) s.id: s};
    final visits = <String, int>{};
    for (final ticket in tickets) {
      final journey = ticket.journey((id) => byId[id]);
      if (journey == null || ticket.phase(journey, now) != TicketPhase.used) {
        continue;
      }
      trips++;
      km += journeyKm(journey, places);
      minutes += journey.duration;
      final month = DateTime(ticket.date.year, ticket.date.month);
      centsByMonth[month] = (centsByMonth[month] ?? 0) + ticket.cents;
      refundedCents += ticket.claimCents ?? 0;
      if (arrivalDelay(journey, ticket.date, trains) < 5) onTime++;
      for (final id in [ticket.from, ticket.to]) {
        visits[id] = (visits[id] ?? 0) + 1;
      }
    }
    topStations = visits.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
  }

  /// Kilograms of CO2 per kilometre: average car minus electric train.
  static const _savedPerKm = 0.171 - 0.035;

  int trips = 0;
  double km = 0;
  int minutes = 0;
  int onTime = 0;
  int refundedCents = 0;
  final Map<DateTime, int> centsByMonth = {};
  late final List<MapEntry<String, int>> topStations;

  double get co2Saved => km * _savedPerKm;
  double get punctuality => trips == 0 ? 0 : onTime / trips;
  int get totalCents => centsByMonth.values.fold(0, (sum, c) => sum + c);

  /// Spending of the last [count] months up to [now], oldest first.
  List<(DateTime, int)> lastMonths(int count, DateTime now) => [
    for (var i = count - 1; i >= 0; i--)
      if (DateTime(now.year, now.month - i) case final month)
        (month, centsByMonth[month] ?? 0),
  ];
}
