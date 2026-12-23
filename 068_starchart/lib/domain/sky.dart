import 'constellation.dart';
import 'deep_sky.dart';
import 'events.dart';
import 'night.dart';
import 'observation.dart';
import 'planet.dart';
import 'site.dart';
import 'target.dart';

/// Read-only snapshot of the catalogue, the observing site and the log.
class Sky {
  Sky({
    required this.now,
    required this.site,
    this.planets = const [],
    this.constellations = const [],
    this.deepSky = const [],
    this.observations = const [],
    this.plan = const [],
    this.showers = const [],
    this.eclipses = const [],
  });

  final DateTime now;
  final Site site;
  final List<Planet> planets;
  final List<Constellation> constellations;
  final List<DeepSkyObject> deepSky;
  final List<Observation> observations;
  final List<PlanItem> plan;
  final List<MeteorShower> showers;
  final List<Eclipse> eclipses;

  late final Night night = Night.at(site, now);

  /// Named stars without duplicates, brightest first.
  late final List<Star> stars = {
    for (final c in constellations)
      for (final s in c.stars) s.name: s,
  }.values.toList()..sort((a, b) => a.magnitude.compareTo(b.magnitude));

  static const moon = MoonTarget();

  late final Map<String, SkyTarget> _targets = {
    moon.targetId: moon,
    for (final p in planets)
      if (!p.isEarth) p.targetId: p,
    for (final c in constellations) c.targetId: c,
    for (final d in deepSky) d.targetId: d,
    for (final s in stars) s.targetId: s,
  };

  Iterable<SkyTarget> get targets => _targets.values;

  SkyTarget? target(String targetId) => _targets[targetId];

  bool isSeen(String targetId) =>
      observations.any((o) => o.targetId == targetId);

  bool isPlanned(String targetId) => plan.any((p) => p.id == targetId);

  /// Planned objects in the order to observe them: visible ones by their best
  /// time, then the rest.
  List<(SkyTarget, Passage)> get orderedPlan =>
      [
        for (final p in plan)
          if (target(p.id) case final t?) (t, night.passage(t)),
      ]..sort((a, b) {
        if (a.$2.isVisible != b.$2.isVisible) return a.$2.isVisible ? -1 : 1;
        final first = a.$2.best, second = b.$2.best;
        return first == null || second == null ? 0 : first.compareTo(second);
      });

  /// Naked-eye planets that are up in tonight's dark or twilight hours.
  List<(Planet, Passage)> get visiblePlanets => [
    for (final p in planets)
      if (!p.isEarth && p.magnitudeAt(now) < 6)
        if (night.passage(p) case final passage when passage.isVisible)
          (p, passage),
  ]..sort((a, b) => a.$2.best!.compareTo(b.$2.best!));

  /// Constellations highest at [time].
  List<(Constellation, double)> overhead(DateTime time) => [
    for (final c in constellations)
      if (site.look(c.center, time).altitude case final altitude
          when altitude > 25)
        (c, altitude),
  ]..sort((a, b) => b.$2.compareTo(a.$2));

  List<SkyEvent> events({int days = 365}) =>
      upcomingEvents(now, showers: showers, eclipses: eclipses, days: days);
}
