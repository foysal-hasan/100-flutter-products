import 'astronomy.dart';
import 'site.dart';
import 'target.dart';

/// The span from local noon to the next noon at a [site], with the times that
/// matter for observing. A time is null when it does not happen, as in polar
/// summer.
class Night {
  Night._(this.site, this.start) {
    double sun(DateTime t) => site.look(sunPosition(t), t).altitude;
    final day = _crossings(sun, start, -0.833);
    sunset = day.falls;
    sunrise = day.rises;
    final civil = _crossings(sun, start, -6);
    _duskStart = civil.falls;
    _duskEnd = civil.rises;
    final astronomical = _crossings(sun, start, -18);
    final nautical = _crossings(sun, start, -12);
    darkStart = astronomical.falls ?? nautical.falls;
    darkEnd = astronomical.rises ?? nautical.rises;
  }

  /// The night in progress at [time], or the coming one during the day.
  factory Night.at(Site site, DateTime time) {
    final local = site.local(time);
    final noon = DateTime(
      local.year,
      local.month,
      local.day - (local.hour < 12 ? 1 : 0),
      12,
    );
    final night = _cached(site, site.instant(noon));
    final over = night.sunrise;
    return over != null && time.isAfter(over)
        ? _cached(site, night.start.add(const Duration(days: 1)))
        : night;
  }

  /// Recent nights, because every screen asks for the same one.
  static final _recent = <Night>[];

  static Night _cached(Site site, DateTime start) {
    for (final n in _recent) {
      if (n.site == site && n.start == start) return n;
    }
    final night = Night._(site, start);
    _recent.add(night);
    if (_recent.length > 4) _recent.removeAt(0);
    return night;
  }

  final _passages = <String, Passage>{};

  final Site site;

  /// Local noon as a UTC instant.
  final DateTime start;
  late final DateTime? sunset;
  late final DateTime? sunrise;

  /// Sun 18 degrees below the horizon, or 12 when it never gets that low.
  late final DateTime? darkStart;
  late final DateTime? darkEnd;
  late final DateTime? _duskStart;
  late final DateTime? _duskEnd;

  Duration get darkness => darkStart == null || darkEnd == null
      ? Duration.zero
      : darkEnd!.difference(darkStart!);

  /// A good moment to show the sky: now if it is dark, else nightfall.
  DateTime showTime(DateTime now) {
    final from = darkStart ?? sunset;
    final to = darkEnd ?? sunrise;
    if (from == null || to == null) return now.toUtc();
    return now.isAfter(from) && now.isBefore(to)
        ? now.toUtc()
        : from.add(const Duration(minutes: 45));
  }

  Passage passage(SkyTarget target) =>
      _passages[target.targetId] ??= _track(target);

  Passage _track(SkyTarget target) {
    double altitude(DateTime t) => site.look(target.positionAt(t), t).altitude;
    final crossing = _crossings(altitude, start, target.riseAltitude);
    // Bright objects are worth a look in twilight already.
    final bright = target.magnitudeAt(start) < 1;
    final from = bright ? _duskStart : darkStart;
    final to = bright ? _duskEnd : darkEnd;
    DateTime? best;
    var bestAltitude = -90.0;
    var top = -90.0;
    for (var m = 0; m <= 24 * 60; m += 5) {
      final t = start.add(Duration(minutes: m));
      final a = altitude(t);
      if (a > top) top = a;
      if (from == null || to == null || t.isBefore(from) || t.isAfter(to)) {
        continue;
      }
      if (a > bestAltitude) {
        bestAltitude = a;
        best = t;
      }
    }
    return Passage(
      rise: crossing.rises,
      set: crossing.falls,
      best: best,
      bestAltitude: bestAltitude,
      highest: top,
      isAlwaysUp:
          crossing.rises == null &&
          crossing.falls == null &&
          top > target.riseAltitude,
    );
  }
}

/// How one object moves through a [Night].
class Passage {
  const Passage({
    required this.rise,
    required this.set,
    required this.best,
    required this.bestAltitude,
    required this.highest,
    required this.isAlwaysUp,
  });

  final DateTime? rise;
  final DateTime? set;

  /// Highest moment while it is dark enough; null without darkness.
  final DateTime? best;
  final double bestAltitude;

  /// Highest altitude in the whole 24 hours.
  final double highest;
  final bool isAlwaysUp;

  bool get neverRises => rise == null && set == null && !isAlwaysUp;

  /// High enough in a dark sky to observe.
  bool get isVisible => best != null && bestAltitude >= 10;
}

/// First rising and first falling crossing of [level] in the 24 hours after
/// [start], to the second.
({DateTime? rises, DateTime? falls}) _crossings(
  double Function(DateTime) altitude,
  DateTime start,
  double level,
) {
  DateTime? rises;
  DateTime? falls;
  const step = Duration(minutes: 10);
  var before = altitude(start) - level;
  for (var i = 1; i <= 144; i++) {
    final time = start.add(step * i);
    final after = altitude(time) - level;
    if (before.isNegative != after.isNegative) {
      var low = time.subtract(step);
      var high = time;
      while (high.difference(low).inSeconds > 1) {
        final middle = low.add(high.difference(low) ~/ 2);
        (altitude(middle) - level).isNegative == before.isNegative
            ? low = middle
            : high = middle;
      }
      before.isNegative ? rises ??= high : falls ??= high;
    }
    before = after;
  }
  return (rises: rises, falls: falls);
}
