import 'package:radiogarden/core/core.dart';

import 'program.dart';

class Alarm extends Entity {
  const Alarm({
    required this.id,
    required this.minute,
    required this.days,
    required this.stationId,
    required this.label,
    this.isOn = true,
    this.fadeSeconds = 30,
  });

  @override
  final String id;

  /// Minutes after midnight.
  final int minute;

  /// ISO weekdays; empty means once.
  final Set<int> days;
  final String stationId;
  final String label;
  final bool isOn;

  /// Time over which the volume rises.
  final int fadeSeconds;

  static const snooze = Duration(minutes: 9);

  bool get isOnce => days.isEmpty;

  String get time =>
      '${'${minute ~/ 60}'.padLeft(2, '0')}:'
      '${'${minute % 60}'.padLeft(2, '0')}';

  String get repeatLabel => isOnce ? 'Once' : describeDays(days);

  /// Next time the alarm rings strictly after [now], or null when off.
  DateTime? nextRing(DateTime now) {
    if (!isOn) return null;
    for (var ahead = 0; ahead <= 7; ahead++) {
      final ring = DateTime(now.year, now.month, now.day + ahead, 0, minute);
      if (ring.isAfter(now) && (isOnce || days.contains(ring.weekday))) {
        return ring;
      }
    }
    return null;
  }

  Alarm copyWith({bool? isOn}) => Alarm(
    id: id,
    minute: minute,
    days: days,
    stationId: stationId,
    label: label,
    isOn: isOn ?? this.isOn,
    fadeSeconds: fadeSeconds,
  );

  @override
  List<Object?> get props => [
    id,
    minute,
    days,
    stationId,
    label,
    isOn,
    fadeSeconds,
  ];
}

/// The alarm that should ring between two clock checks, or null.
Alarm? dueAlarm(List<Alarm> alarms, DateTime since, DateTime now) =>
    alarms.where((a) => !(a.nextRing(since)?.isAfter(now) ?? true)).firstOrNull;
