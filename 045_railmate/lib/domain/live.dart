import 'package:railmate/core/core.dart';

import 'journey.dart';
import 'network.dart';

/// Simulated running of a train on one day, stable for the same input.
class LiveTrain extends Equatable {
  const LiveTrain({
    required this.delay,
    required this.position,
    required this.isRunning,
    required this.hasFinished,
    required this.busyness,
    this.reason = '',
  });

  factory LiveTrain.of(Train train, DateTime date, DateTime now) {
    final hash = '${train.id}${date.year}-${date.month}-${date.day}'.codeUnits
        .fold(17, (h, c) => (h * 37 + c) % 99991);
    final delay = delayOf(train, date);
    final midnight = DateTime(date.year, date.month, date.day);
    final minute = now.difference(midnight).inSeconds / 60 - delay;
    final first = train.stops.first.minutes;
    final last = train.stops.last.minutes;
    return LiveTrain(
      delay: delay,
      reason: delay == 0
          ? ''
          : const [
              'Signal check',
              'Late arrival of the train',
              'Busy platform',
              'Speed limit on the line',
            ][hash % 4],
      position: _position(train.stops, minute),
      isRunning: minute >= first && minute < last,
      hasFinished: minute >= last,
      busyness: hash % 3,
    );
  }

  /// Minutes behind schedule on [date]; most trains are on time.
  static int delayOf(Train train, DateTime date) {
    final hash = '${train.id}${date.year}-${date.month}-${date.day}'.codeUnits
        .fold(17, (h, c) => (h * 37 + c) % 99991);
    return switch (hash % 20) {
      0 => 64,
      1 => 34,
      2 || 3 => 17,
      4 || 5 || 6 => 6,
      _ => 0,
    };
  }

  /// Index of the last stop left plus the way to the next one, so 2.5 is
  /// halfway between the third and fourth stop.
  static double _position(List<Stop> stops, double minute) {
    if (minute <= stops.first.minutes) return 0;
    for (var i = 1; i < stops.length; i++) {
      if (minute < stops[i].minutes) {
        final previous = stops[i - 1].minutes;
        return i - 1 + (minute - previous) / (stops[i].minutes - previous);
      }
    }
    return stops.length - 1;
  }

  final int delay;
  final String reason;
  final double position;
  final bool isRunning;
  final bool hasFinished;

  /// 0 quiet, 1 normal, 2 busy.
  final int busyness;

  String get label => delay == 0 ? 'On time' : '$delay min late';

  @override
  List<Object?> get props => [
    delay, reason, position, isRunning, hasFinished, busyness, //
  ];
}

/// Minutes by which [journey] really arrived late on [date]. A missed
/// connection continues with the next possible train.
int arrivalDelay(Journey journey, DateTime date, List<Train> trains) {
  for (final (i, leg) in journey.legs.indexed) {
    final arrived = leg.arrives + LiveTrain.delayOf(leg.train, date);
    if (i == journey.legs.length - 1) return arrived - journey.arrives;
    final next = journey.legs[i + 1];
    if (arrived <= next.departs + LiveTrain.delayOf(next.train, date)) continue;
    final onward = planJourneys(
      trains,
      from: leg.to,
      to: journey.to,
      date: date,
      after: arrived,
      minTransfer: 0,
    ).firstOrNull;
    // Without another train that day the traveller is stranded.
    return onward == null ? 240 : onward.arrives - journey.arrives;
  }
  return 0;
}

/// Share of the fare paid back for arriving [minutes] late.
double compensationShare(int minutes) => switch (minutes) {
  >= 60 => 1,
  >= 30 => 0.5,
  >= 15 => 0.25,
  _ => 0,
};

/// One line of a station board.
class Departure extends Equatable {
  const Departure({
    required this.train,
    required this.stop,
    required this.live,
  });

  final Train train;
  final Stop stop;
  final LiveTrain live;

  int get expected => stop.minutes + live.delay;

  @override
  List<Object?> get props => [train.id, stop, live.delay];
}

/// Trains leaving [stationId] from [now] on, by scheduled time. Late trains
/// stay on the board until they have left.
List<Departure> departuresFrom(
  List<Train> trains,
  String stationId, {
  required DateTime date,
  required DateTime now,
  int limit = 20,
}) {
  final minute = date.isSameDay(now) ? now.hour * 60 + now.minute : 0;
  final board = <Departure>[];
  for (final train in trains.where((t) => t.runsOn(date))) {
    final i = train.indexOf(stationId);
    if (i < 0 || i == train.stops.length - 1) continue;
    final live = LiveTrain.of(train, date, now);
    if (train.stops[i].minutes + live.delay < minute) continue;
    board.add(Departure(train: train, stop: train.stops[i], live: live));
  }
  board.sort((a, b) => a.stop.minutes.compareTo(b.stop.minutes));
  return board.take(limit).toList();
}
