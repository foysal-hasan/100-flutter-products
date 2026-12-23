import 'package:stridemap/core/core.dart';

import 'run.dart';

class Race extends Entity {
  const Race({
    required this.id,
    required this.name,
    required this.location,
    required this.date,
    required this.distanceKm,
    required this.targetSeconds,
    this.resultRunId,
  });

  @override
  final String id;
  final String name;
  final String location;
  final DateTime date;
  final double distanceKm;
  final int targetSeconds;

  /// The run recorded on race day.
  final String? resultRunId;

  double get targetPace => averagePace(targetSeconds, distanceKm);

  int daysLeft(DateTime now) => DateTime.utc(
    date.year,
    date.month,
    date.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;

  Race withResult(String? runId) => Race(
    id: id,
    name: name,
    location: location,
    date: date,
    distanceKm: distanceKm,
    targetSeconds: targetSeconds,
    resultRunId: runId,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    location,
    date,
    distanceKm,
    targetSeconds,
    resultRunId,
  ];
}

/// The soonest race that has not passed.
Race? nextRace(Iterable<Race> races, DateTime now) {
  final upcoming = races.where((r) => r.daysLeft(now) >= 0).toList()
    ..sort((a, b) => a.date.compareTo(b.date));
  return upcoming.firstOrNull;
}

/// Runs that could be the result of [race]: same day, about the distance.
List<Run> resultCandidates(Race race, Iterable<Run> runs) => [
  for (final run in runs)
    if (run.startedAt.isSameDay(race.date) &&
        run.distanceKm >= race.distanceKm * 0.95)
      run,
];
