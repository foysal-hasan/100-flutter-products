import 'package:starchart/core/core.dart';

import 'astronomy.dart';
import 'orbits.dart';
import 'moon_phase.dart';

/// A yearly meteor shower. Dates are month and day.
class MeteorShower extends Entity {
  const MeteorShower({
    required this.id,
    required this.name,
    required this.peakMonth,
    required this.peakDay,
    required this.rate,
    required this.parent,
    required this.ra,
    required this.dec,
    required this.note,
  });

  @override
  final String id;
  final String name;
  final int peakMonth;
  final int peakDay;

  /// Meteors an hour under a perfect sky with the radiant overhead.
  final int rate;
  final String parent;

  /// Radiant in degrees.
  final double ra;
  final double dec;
  final String note;

  @override
  List<Object?> get props => [id, name, peakMonth, peakDay, rate];
}

class Eclipse extends Entity {
  const Eclipse({
    required this.id,
    required this.date,
    required this.isSolar,
    required this.type,
    required this.region,
  });

  @override
  final String id;

  /// UTC date.
  final DateTime date;
  final bool isSolar;

  /// `total`, `annular`, `partial` or `penumbral`.
  final String type;
  final String region;

  @override
  List<Object?> get props => [id, date, isSolar, type, region];
}

enum EventKind {
  meteors('Meteors'),
  eclipse('Eclipses'),
  moon('Moon'),
  planet('Planets'),
  season('Seasons');

  const EventKind(this.label);
  final String label;
}

class SkyEvent extends Equatable {
  const SkyEvent({
    required this.id,
    required this.kind,
    required this.at,
    required this.title,
    required this.body,
    this.targetId,
  });

  final String id;
  final EventKind kind;
  final DateTime at;
  final String title;
  final String body;

  /// Object the event is about.
  final String? targetId;

  @override
  List<Object?> get props => [id, kind, at, title, body, targetId];
}

/// Events in the [days] after [from], soonest first.
List<SkyEvent> upcomingEvents(
  DateTime from, {
  required List<MeteorShower> showers,
  required List<Eclipse> eclipses,
  int days = 365,
}) {
  final start = from.toUtc();
  final end = start.add(Duration(days: days));
  // An event stays listed until the day after it.
  final keep = start.subtract(const Duration(days: 1));
  bool within(DateTime t) => t.isAfter(keep) && t.isBefore(end);
  final events = <SkyEvent>[
    for (final s in showers)
      for (final year in [start.year, start.year + 1])
        if (DateTime.utc(year, s.peakMonth, s.peakDay, 23) case final peak
            when within(peak))
          SkyEvent(
            id: 'meteor_${s.id}_$year',
            kind: EventKind.meteors,
            at: peak,
            title: '${s.name} peak',
            body:
                'Up to ${s.rate} meteors an hour in a dark sky. ${_moonlight(peak)}',
            targetId: s.id,
          ),
    for (final e in eclipses)
      if (within(e.date))
        SkyEvent(
          id: 'eclipse_${e.id}',
          kind: EventKind.eclipse,
          at: e.date,
          title:
              '${e.type[0].toUpperCase()}${e.type.substring(1)} ${e.isSolar ? 'solar' : 'lunar'} eclipse',
          body: 'Visible from ${e.region}.',
        ),
    ..._moons(start, end),
    ..._seasons(start, end),
    ..._oppositions(start, end),
  ];
  return events..sort((a, b) => a.at.compareTo(b.at));
}

String _moonlight(DateTime time) {
  final lit = MoonPhase(time).illumination;
  return switch (lit) {
    < 0.25 => 'The Moon will not get in the way.',
    < 0.6 => 'Some moonlight, ${Fmt.percent(lit)} lit.',
    _ => 'Bright moonlight will hide the faint ones.',
  };
}

Iterable<SkyEvent> _moons(DateTime start, DateTime end) sync* {
  for (final (phase, name) in [(0.0, 'New Moon'), (0.5, 'Full Moon')]) {
    var time = MoonPhase(start).next(phase);
    while (time.isBefore(end)) {
      yield SkyEvent(
        id: 'moon_${name}_${Fmt.pattern('yyyyMMdd', time)}',
        kind: EventKind.moon,
        at: time,
        title: name,
        body: phase == 0
            ? 'Darkest nights of the month, best for faint objects.'
            : 'Up all night. Good for the Moon itself, poor for galaxies.',
        targetId: 'moon:moon',
      );
      time = MoonPhase(time.add(const Duration(days: 5))).next(phase);
    }
  }
}

Iterable<SkyEvent> _seasons(DateTime start, DateTime end) sync* {
  const names = {
    0: ('March equinox', 'Day and night are about equally long everywhere.'),
    90: ('June solstice', 'Longest day in the north, shortest in the south.'),
    180: ('September equinox', 'Day and night are about equally long again.'),
    270: ('December solstice', 'Longest night in the north.'),
  };
  for (final MapEntry(key: longitude, value: (title, body)) in names.entries) {
    var time = start;
    var ahead = (longitude - sunLongitude(time)) % 360;
    for (var i = 0; i < 6; i++) {
      time = time.add(Duration(minutes: (ahead * 365.25 / 360 * 1440).round()));
      ahead = (longitude - sunLongitude(time) + 180) % 360 - 180;
    }
    if (time.isBefore(end)) {
      yield SkyEvent(
        id: 'season_${longitude}_${time.year}',
        kind: EventKind.season,
        at: time,
        title: title,
        body: body,
      );
    }
  }
}

/// Moments when an outer planet stands opposite the Sun.
Iterable<SkyEvent> _oppositions(DateTime start, DateTime end) sync* {
  for (final (id, name) in [
    ('mars', 'Mars'),
    ('jupiter', 'Jupiter'),
    ('saturn', 'Saturn'),
  ]) {
    double angle(DateTime t) =>
        separation(planetPosition(id, t), sunPosition(t));
    var before = angle(start.subtract(const Duration(days: 2)));
    var here = angle(start.subtract(const Duration(days: 1)));
    for (
      var day = start;
      day.isBefore(end);
      day = day.add(const Duration(days: 1))
    ) {
      final after = angle(day);
      if (here > 170 && here >= before && here > after) {
        yield SkyEvent(
          id: 'opposition_${id}_${day.year}',
          kind: EventKind.planet,
          at: day.subtract(const Duration(days: 1)),
          title: '$name at opposition',
          body: 'Closest and brightest of the year, visible all night.',
          targetId: 'planet:$id',
        );
      }
      before = here;
      here = after;
    }
  }
}

/// Rough hourly count for one observer. The population index of 2.2 is typical
/// for the major showers.
int expectedMeteors({
  required int idealRate,
  required double radiantAltitude,
  required double limitingMagnitude,
}) {
  if (radiantAltitude <= 5) return 0;
  var rate = idealRate * sinDeg(radiantAltitude);
  for (var gap = 6.5 - limitingMagnitude; gap > 0; gap -= 1) {
    rate /= gap >= 1 ? 2.2 : 1 + 1.2 * gap;
  }
  return rate.round();
}
