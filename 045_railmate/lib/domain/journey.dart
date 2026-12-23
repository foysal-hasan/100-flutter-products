import 'package:railmate/core/core.dart';

import 'network.dart';

/// A ride on one train.
class JourneyLeg extends Equatable {
  const JourneyLeg({required this.train, required this.from, required this.to});

  final Train train;
  final String from;
  final String to;

  List<Stop> get stops => train.between(from, to);
  int get departs => stops.first.minutes;
  int get arrives => stops.last.minutes;

  @override
  List<Object?> get props => [train.id, from, to];
}

class Journey extends Equatable {
  const Journey(this.legs);

  final List<JourneyLeg> legs;

  String get from => legs.first.from;
  String get to => legs.last.to;
  int get departs => legs.first.departs;
  int get arrives => legs.last.arrives;
  int get duration => arrives - departs;
  int get changes => legs.length - 1;

  /// Minutes between arriving on leg [index] and leaving on the next one.
  int transferAfter(int index) => legs[index + 1].departs - legs[index].arrives;

  @override
  List<Object?> get props => [legs];
}

/// Journeys from [from] to [to] that leave at or after [after], in order of
/// departure. For each first train it keeps the earliest arrival, then drops
/// journeys that leave earlier without arriving earlier than another one.
List<Journey> planJourneys(
  List<Train> trains, {
  required String from,
  required String to,
  required DateTime date,
  int after = 0,
  int minTransfer = 7,
  int maxChanges = 2,
  int limit = 8,
}) {
  if (from == to) return const [];
  final running = trains.where((t) => t.runsOn(date)).toList();
  final starts =
      running.where((t) {
        final i = t.indexOf(from);
        return i >= 0 && i < t.stops.length - 1 && t.stops[i].minutes >= after;
      }).toList()..sort(
        (a, b) => a.stops[a.indexOf(from)].minutes.compareTo(
          b.stops[b.indexOf(from)].minutes,
        ),
      );
  final found = <Journey>[];
  for (final first in starts) {
    final journey = _fastest(first, running, from, to, minTransfer, maxChanges);
    if (journey != null) found.add(journey);
  }
  final useful = [
    for (final j in found)
      if (!found.any((o) => o != j && _dominates(o, j))) j,
  ];
  return useful.take(limit).toList();
}

bool _dominates(Journey a, Journey b) {
  if (a.departs < b.departs || a.arrives > b.arrives) return false;
  return a.departs > b.departs ||
      a.arrives < b.arrives ||
      a.changes < b.changes;
}

Journey? _fastest(
  Train first,
  List<Train> trains,
  String from,
  String to,
  int minTransfer,
  int maxChanges,
) {
  // Earliest known way to each station, improved with one more train per round.
  final best = <String, List<JourneyLeg>>{};
  var frontier = <String>{};
  void ride(Train train, String at, List<JourneyLeg> before) {
    final start = train.indexOf(at);
    for (final stop in train.stops.skip(start + 1)) {
      final known = best[stop.stationId];
      if (stop.stationId == from ||
          (known != null && known.last.arrives <= stop.minutes)) {
        continue;
      }
      best[stop.stationId] = [
        ...before,
        JourneyLeg(train: train, from: at, to: stop.stationId),
      ];
      frontier.add(stop.stationId);
    }
  }

  ride(first, from, const []);
  for (var round = 0; round < maxChanges; round++) {
    final reached = frontier;
    frontier = {};
    final snapshot = {for (final s in reached) s: best[s]!};
    for (final MapEntry(key: station, value: legs) in snapshot.entries) {
      if (station == to) continue;
      final ready = legs.last.arrives + minTransfer;
      for (final train in trains) {
        final i = train.indexOf(station);
        if (i < 0 ||
            i == train.stops.length - 1 ||
            train.stops[i].minutes < ready ||
            legs.any((l) => l.train.id == train.id)) {
          continue;
        }
        ride(train, station, legs);
      }
    }
  }
  final legs = best[to];
  return legs == null ? null : Journey(legs);
}

enum JourneySort { departure, fastest, fewestChanges }

List<Journey> arrangeJourneys(
  List<Journey> all, {
  JourneySort sort = JourneySort.departure,
  bool directOnly = false,
}) => all.where((j) => !directOnly || j.changes == 0).toList()
  ..sort((a, b) {
    final first = switch (sort) {
      JourneySort.departure => 0,
      JourneySort.fastest => a.duration.compareTo(b.duration),
      JourneySort.fewestChanges => a.changes.compareTo(b.changes),
    };
    return first != 0 ? first : a.departs.compareTo(b.departs);
  });
