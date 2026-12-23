import 'dart:math' as math;

import 'package:railmate/core/core.dart';

/// Where a station name sits on the map, clear of the lines.
enum LabelSide { right, left, above, below, belowLeft }

class Station extends Entity {
  const Station({
    required this.id,
    required this.name,
    required this.x,
    required this.y,
    this.facilities = const [],
    this.label = LabelSide.right,
  });

  @override
  final String id;
  final String name;

  /// Position on the schematic map, 0 to 10 on both axes.
  final double x;
  final double y;
  final List<String> facilities;
  final LabelSide label;

  static const _kmPerUnit = 14;

  double distanceTo(Station other) =>
      math.sqrt(math.pow(x - other.x, 2) + math.pow(y - other.y, 2)) *
      _kmPerUnit;

  @override
  List<Object?> get props => [id, name, x, y, facilities, label];
}

class RailLine extends Entity {
  const RailLine({
    required this.id,
    required this.name,
    required this.color,
    required this.stationIds,
  });

  @override
  final String id;
  final String name;
  final int color;

  /// In travel order.
  final List<String> stationIds;

  @override
  List<Object?> get props => [id, name, color, stationIds];
}

class Stop extends Equatable {
  const Stop(this.stationId, this.minutes, {this.platform = 1});

  final String stationId;

  /// Scheduled departure in minutes after midnight; arrival at the last stop.
  final int minutes;
  final int platform;

  @override
  List<Object?> get props => [stationId, minutes, platform];
}

class Train extends Entity {
  const Train({
    required this.id,
    required this.name,
    required this.lineId,
    required this.stops,
    this.weekdaysOnly = false,
  });

  @override
  final String id;
  final String name;
  final String lineId;
  final List<Stop> stops;
  final bool weekdaysOnly;

  int indexOf(String stationId) =>
      stops.indexWhere((s) => s.stationId == stationId);

  /// True when the train calls at [from] before [to].
  bool serves(String from, String to) =>
      indexOf(from) >= 0 && indexOf(to) > indexOf(from);

  bool runsOn(DateTime date) =>
      !weekdaysOnly || date.weekday <= DateTime.friday;

  List<Stop> between(String from, String to) =>
      stops.sublist(indexOf(from), indexOf(to) + 1);

  @override
  List<Object?> get props => [id, name, lineId, stops, weekdaysOnly];
}

/// `08:05`; times after midnight wrap.
String clockOf(int minutes) {
  final m = minutes % 1440;
  return '${(m ~/ 60).toString().padLeft(2, '0')}:'
      '${(m % 60).toString().padLeft(2, '0')}';
}

/// `48 min` or `1 h 12`.
String durationOf(int minutes) => minutes < 60
    ? '$minutes min'
    : minutes % 60 == 0
    ? '${minutes ~/ 60} h'
    : '${minutes ~/ 60} h ${'${minutes % 60}'.padLeft(2, '0')}';
