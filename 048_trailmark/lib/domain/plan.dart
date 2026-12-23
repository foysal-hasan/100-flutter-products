import 'dart:math' as math;

import 'package:trailmark/core/core.dart';

import 'trail.dart';

/// Approximate daylight at 47 degrees north, in local time.
({DateTime sunrise, DateTime sunset}) daylight(DateTime date) {
  final day = date.dateOnly.difference(DateTime(date.year)).inDays + 1;
  final declination =
      23.44 * math.pi / 180 * math.sin(2 * math.pi * (284 + day) / 365);
  const latitude = 47 * math.pi / 180;
  final angle = math.acos(-math.tan(latitude) * math.tan(declination));
  final half = (angle * 12 / math.pi * 60).round();
  final noon = DateTime(
    date.year,
    date.month,
    date.day,
    date.month >= 4 && date.month <= 10 ? 13 : 12,
    15,
  );
  return (
    sunrise: noon.subtract(Duration(minutes: half)),
    sunset: noon.add(Duration(minutes: half)),
  );
}

enum LightRisk { fine, tight, dark }

/// A hike on the calendar with its packing list.
class PlannedHike extends Entity {
  const PlannedHike({
    required this.id,
    required this.trailId,
    required this.start,
    this.people = 1,
    this.note = '',
    this.packed = const [],
  });

  @override
  final String id;
  final String trailId;
  final DateTime start;
  final int people;
  final String note;

  /// Names of packed items.
  final List<String> packed;

  DateTime finish(Trail trail, Pace pace) => start.add(trail.estimate(pace));

  /// Compares the estimated finish with sunset. [margin] is the wanted buffer.
  LightRisk lightRisk(Trail trail, Pace pace, Duration margin) {
    final sunset = daylight(start).sunset;
    final end = finish(trail, pace);
    if (end.isAfter(sunset)) return LightRisk.dark;
    return end.add(margin).isAfter(sunset) ? LightRisk.tight : LightRisk.fine;
  }

  /// Latest start that still finishes [margin] before sunset.
  static DateTime latestStart(
    Trail trail,
    DateTime date,
    Pace pace,
    Duration margin,
  ) => daylight(date).sunset.subtract(trail.estimate(pace) + margin);

  static String? validate(
    DateTime start, {
    required DateTime now,
    required Iterable<PlannedHike> existing,
    String? ignoreId,
  }) {
    if (start.isBefore(now)) return 'Choose a time in the future';
    final sameDay = existing.any(
      (p) => p.id != ignoreId && p.start.isSameDay(start),
    );
    return sameDay ? 'You already have a hike planned that day' : null;
  }

  PlannedHike copyWith({List<String>? packed}) => PlannedHike(
    id: id,
    trailId: trailId,
    start: start,
    people: people,
    note: note,
    packed: packed ?? this.packed,
  );

  @override
  List<Object?> get props => [id, trailId, start, people, note, packed];
}

class PackItem extends Equatable {
  const PackItem(this.name, this.reason);

  final String name;
  final String reason;

  @override
  List<Object?> get props => [name, reason];
}

/// Packing list derived from the trail, season, party and daylight.
List<PackItem> packingList(Trail trail, PlannedHike plan, Pace pace) {
  final hours = trail.estimate(pace).inMinutes / 60;
  final litres = math.max(1, (hours * 0.5 * 2).ceil() / 2) * plan.people;
  final month = plan.start.month;
  final cold = month >= 11 || month <= 3;
  final risk = plan.lightRisk(trail, pace, const Duration(hours: 1));
  return [
    PackItem(
      'Water, ${Fmt.number(litres, decimals: litres % 1 == 0 ? 0 : 1)} L',
      'Half a litre per person and hour',
    ),
    PackItem('Snacks', hours > 3 ? 'And lunch, it is a long one' : 'A bite'),
    const PackItem('Charged phone', 'With the trail saved offline'),
    const PackItem('First aid kit', 'Always'),
    const PackItem('Rain shell', 'Weather turns quickly'),
    if (risk != LightRisk.fine)
      const PackItem('Head torch', 'You finish close to sunset'),
    if (cold) const PackItem('Warm layer and gloves', 'Cold season'),
    if (cold && trail.summit > 1000)
      const PackItem('Microspikes', 'Ice is likely above 1,000 m'),
    if (trail.difficulty == Difficulty.hard)
      const PackItem('Trekking poles', 'Steep and loose ground'),
    if (trail.features.contains(TrailFeature.exposed))
      const PackItem('Helmet', 'Exposed sections with rockfall'),
    if (trail.features.contains(TrailFeature.lake) && !cold)
      const PackItem('Swimwear and towel', 'There is a lake'),
    if (!cold && trail.features.contains(TrailFeature.coast))
      const PackItem('Sunscreen', 'No shade on the coast'),
  ];
}
