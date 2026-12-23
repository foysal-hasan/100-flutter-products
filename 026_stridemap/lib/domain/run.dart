import 'package:stridemap/core/core.dart';

import 'units.dart';

export 'units.dart';

enum RunType {
  easy('Easy'),
  long('Long'),
  tempo('Tempo'),
  intervals('Intervals'),
  recovery('Recovery'),
  race('Race');

  const RunType(this.label);

  final String label;
}

class Run extends Entity {
  const Run({
    required this.id,
    required this.title,
    required this.startedAt,
    required this.distanceKm,
    required this.seconds,
    required this.splits,
    required this.routeSeed,
    this.type = RunType.easy,
    this.effort = 3,
    this.elevation = const [],
    this.routeId,
    this.shoeId,
    this.heartRate,
    this.notes = '',
    this.isManual = false,
  });

  @override
  final String id;
  final String title;
  final RunType type;
  final DateTime startedAt;
  final double distanceKm;
  final int seconds;

  /// Seconds taken for each completed kilometre.
  final List<int> splits;

  /// Altitude samples in metres, evenly spaced over the distance.
  final List<int> elevation;

  /// Selects the drawn route shape.
  final int routeSeed;
  final String? routeId;
  final String? shoeId;

  /// Perceived effort from 1 (very easy) to 5 (all out).
  final int effort;

  /// Average beats per minute, when the runner entered it.
  final int? heartRate;
  final String notes;

  /// Entered by hand, so there is no recorded route.
  final bool isManual;

  double get paceSeconds => averagePace(seconds, distanceKm);

  int get elevationGain {
    var gain = 0;
    for (var i = 1; i < elevation.length; i++) {
      final step = elevation[i] - elevation[i - 1];
      if (step > 0) gain += step;
    }
    return gain;
  }

  /// Rough estimate: about one kilocalorie per kilogram per kilometre.
  int calories(double weightKg) => (distanceKm * weightKg * 1.036).round();

  /// True when the second half was faster than the first.
  bool get isNegativeSplit {
    if (splits.length < 2) return false;
    final half = splits.length ~/ 2;
    int sum(Iterable<int> values) => values.fold(0, (a, b) => a + b);
    return sum(splits.skip(splits.length - half)) < sum(splits.take(half));
  }

  /// Time on the clock when this run had covered [km], assuming an even pace
  /// inside each kilometre. Null past the end of the run.
  double? timeAt(double km) {
    if (km > distanceKm || km < 0) return null;
    final whole = km.floor();
    if (whole >= splits.length) {
      final done = splits.fold(0, (a, b) => a + b);
      final rest = distanceKm - splits.length;
      if (rest <= 0) return done.toDouble();
      return done + (seconds - done) * (km - splits.length) / rest;
    }
    final before = splits.take(whole).fold(0, (a, b) => a + b);
    return before + splits[whole] * (km - whole);
  }

  /// This run, linked to a saved route.
  Run onRoute(String routeId) => Run(
    id: id,
    title: title,
    type: type,
    startedAt: startedAt,
    distanceKm: distanceKm,
    seconds: seconds,
    splits: splits,
    elevation: elevation,
    routeSeed: routeSeed,
    routeId: routeId,
    shoeId: shoeId,
    effort: effort,
    heartRate: heartRate,
    notes: notes,
    isManual: isManual,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    type,
    startedAt,
    distanceKm,
    seconds,
    splits,
    elevation,
    routeSeed,
    routeId,
    shoeId,
    effort,
    heartRate,
    notes,
    isManual,
  ];
}
