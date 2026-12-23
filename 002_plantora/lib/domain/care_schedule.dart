import 'dart:math' as math;

import 'package:plantora/core/core.dart';

import 'garden.dart';
import 'plant.dart';
import 'space.dart';

enum Season { spring, summer, autumn, winter }

Season seasonOf(DateTime date, {bool isSouthern = false}) {
  final month = isSouthern ? (date.month + 5) % 12 + 1 : date.month;
  return switch (month) {
    3 || 4 || 5 => Season.spring,
    6 || 7 || 8 => Season.summer,
    9 || 10 || 11 => Season.autumn,
    _ => Season.winter,
  };
}

/// One thing to do for one plant.
class CareTask extends Equatable {
  const CareTask({
    required this.plant,
    required this.species,
    required this.kind,
    required this.dueOn,
  });

  final GardenPlant plant;
  final Plant species;
  final CareKind kind;

  /// Date without time.
  final DateTime dueOn;

  /// Negative when overdue, zero today.
  int daysLeft(DateTime now) => daysBetween(now, dueOn);

  @override
  List<Object?> get props => [plant, species, kind, dueOn];
}

/// Calendar days from [from] to [to], unaffected by clock changes.
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// Turns species needs, the spot, the season and the care log into due dates.
class CareSchedule {
  CareSchedule({
    required List<Plant> species,
    required List<Space> spaces,
    required List<CareEvent> events,
    required this.now,
    this.isSouthern = false,
  }) : _species = {for (final plant in species) plant.id: plant},
       _spaces = {for (final space in spaces) space.id: space},
       _events = events;

  final Map<String, Plant> _species;
  final Map<String, Space> _spaces;
  final List<CareEvent> _events;
  final bool isSouthern;
  final DateTime now;

  static const repotAfterDays = 540;

  Plant? speciesOf(GardenPlant plant) => _species[plant.speciesId];

  Space? spaceOf(GardenPlant plant) => _spaces[plant.spaceId];

  /// Days between waterings at [date]: slower in winter, low light and large
  /// pots, faster in summer and strong light.
  int waterInterval(GardenPlant plant, DateTime date) {
    final species = _species[plant.speciesId];
    if (species == null) return 7;
    final season = switch (seasonOf(date, isSouthern: isSouthern)) {
      Season.winter => 1.4,
      Season.summer => 0.85,
      _ => 1.0,
    };
    final light = (spaceOf(plant)?.light ?? species.light) - species.light;
    final brightness = light > 0
        ? 0.85
        : light < 0
        ? 1.2
        : 1.0;
    final pot = plant.potCm > 20 ? 1.15 : 1.0;
    return math.max(1, (species.waterDays * season * brightness * pot).round());
  }

  DateTime? lastDone(GardenPlant plant, CareKind kind) {
    DateTime? last;
    for (final event in _events) {
      if (event.plantId != plant.id || event.kind != kind) continue;
      if (last == null || event.at.isAfter(last)) last = event.at;
    }
    return last;
  }

  int wateringsSince(GardenPlant plant, DateTime since) => _events
      .where(
        (e) =>
            e.plantId == plant.id &&
            e.kind == CareKind.water &&
            e.at.isAfter(since),
      )
      .length;

  /// Next date for [kind], or null when the plant does not need it.
  DateTime? dueOn(GardenPlant plant, CareKind kind) {
    final species = _species[plant.speciesId];
    if (species == null) return null;
    final last = lastDone(plant, kind) ?? plant.acquiredAt;
    final needsMist =
        species.humidity == 3 && (spaceOf(plant)?.humidity ?? 2) < 3;
    final interval = switch (kind) {
      CareKind.water => waterInterval(plant, last),
      CareKind.feed => species.feedDays,
      CareKind.mist => needsMist ? 3 : null,
      CareKind.repot => repotAfterDays,
    };
    if (interval == null) return null;
    var due = DateTime(last.year, last.month, last.day + interval);
    // Feeding and repotting wait for growth to restart, also when they were
    // missed before winter.
    if (kind == CareKind.feed || kind == CareKind.repot) {
      final isWinter = seasonOf(now, isSouthern: isSouthern) == Season.winter;
      if (isWinter && due.isBefore(now)) due = now.dateOnly;
      while (seasonOf(due, isSouthern: isSouthern) == Season.winter) {
        due = DateTime(due.year, due.month + 1);
      }
    }
    final snoozed = plant.snoozedUntil[kind];
    return snoozed != null && snoozed.isAfter(due) ? snoozed.dateOnly : due;
  }

  /// Next task of every kind for [plants], soonest first.
  List<CareTask> tasks(List<GardenPlant> plants) =>
      [
        for (final plant in plants)
          if (_species[plant.speciesId] case final species?)
            for (final kind in CareKind.values)
              if (dueOn(plant, kind) case final due?)
                CareTask(
                  plant: plant,
                  species: species,
                  kind: kind,
                  dueOn: due,
                ),
      ]..sort((a, b) {
        final byDate = a.dueOn.compareTo(b.dueOn);
        return byDate != 0 ? byDate : a.kind.index.compareTo(b.kind.index);
      });

  /// Waterings of [plant] that fall between [from] and [until], both included.
  List<DateTime> wateringsBetween(
    GardenPlant plant,
    DateTime from,
    DateTime until,
  ) {
    final first = dueOn(plant, CareKind.water);
    if (first == null) return const [];
    var next = first.isBefore(from.dateOnly) ? from.dateOnly : first;
    final dates = <DateTime>[];
    while (!next.isAfter(until.dateOnly)) {
      dates.add(next);
      next = DateTime(
        next.year,
        next.month,
        next.day + waterInterval(plant, next),
      );
    }
    return dates;
  }

  /// Share of waterings since [since] that came no more than a day late, or
  /// null without at least two waterings of any plant.
  double? onTimeRate(List<GardenPlant> plants, DateTime since) {
    var onTime = 0;
    var total = 0;
    for (final plant in plants) {
      final dates = [
        for (final event in _events)
          if (event.plantId == plant.id && event.kind == CareKind.water)
            event.at,
      ]..sort();
      for (var i = 1; i < dates.length; i++) {
        if (dates[i].isBefore(since)) continue;
        total++;
        final gap = daysBetween(dates[i - 1], dates[i]);
        if (gap <= waterInterval(plant, dates[i - 1]) + 1) onTime++;
      }
    }
    return total == 0 ? null : onTime / total;
  }
}

/// Plain instructions for whoever looks after the plants from [from] to
/// [until].
String sitterSheet({
  required CareSchedule schedule,
  required List<GardenPlant> plants,
  required DateTime from,
  required DateTime until,
}) {
  final buffer = StringBuffer(
    'Plant care, ${Fmt.date(from)} to ${Fmt.date(until)}\n',
  );
  for (final plant in plants) {
    final dates = schedule.wateringsBetween(plant, from, until);
    final place = schedule.spaceOf(plant)?.name;
    buffer.writeln();
    buffer.writeln(
      '${plant.nickname} (${schedule.speciesOf(plant)?.name ?? 'plant'}'
      '${place == null ? '' : ', $place'})',
    );
    buffer.writeln(
      dates.isEmpty
          ? '  No watering needed.'
          : '  Water on ${dates.map(Fmt.weekday).join('; ')}.',
    );
  }
  return buffer.toString().trimRight();
}
