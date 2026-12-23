import 'package:medimate/core/core.dart';

import 'dose.dart';
import 'medication.dart';

enum DoseState { taken, skipped, missed, late, due, upcoming }

/// One planned dose and what became of it.
class PlannedDose extends Equatable {
  const PlannedDose({
    required this.medication,
    required this.day,
    required this.minutes,
    required this.state,
    this.log,
  });

  final Medication medication;
  final DateTime day;
  final int minutes;
  final DoseState state;
  final DoseLog? log;

  DateTime get at => DateTime(day.year, day.month, day.day, 0, minutes);

  bool get isOpen => log == null;

  @override
  List<Object?> get props => [medication, day, minutes, state, log];
}

/// Answers schedule and adherence questions for a set of medications.
class DoseBook {
  DoseBook({
    required this.medications,
    required Iterable<DoseLog> logs,
    required this.now,
    this.graceMinutes = 60,
  }) {
    final ids = {for (final m in medications) m.id};
    for (final log in logs) {
      if (!ids.contains(log.medicationId)) continue;
      (_byDay[_key(log.medicationId, log.day)] ??= []).add(log);
    }
  }

  final List<Medication> medications;
  final DateTime now;

  /// A dose is late once this much time passed after its planned minute.
  final int graceMinutes;
  final Map<String, List<DoseLog>> _byDay = {};

  static String _key(String id, DateTime day) =>
      '$id|${day.year}-${day.month}-${day.day}';

  Iterable<DoseLog> get logs => _byDay.values.expand((logs) => logs);

  /// Planned minutes of [med] on [day] with their logs. A dose logged before
  /// the times were edited keeps its own minute and fills the nearest slot, so
  /// changing a schedule never turns past doses into missed ones.
  List<(int, DoseLog?)> _slots(Medication med, DateTime day) {
    if (med.isAsNeeded) return const [];
    final logs = _byDay[_key(med.id, day)] ?? const [];
    final open = med.occursOn(day) ? [...med.times] : <int>[];
    final moved = <DoseLog>[];
    final slots = <(int, DoseLog?)>[];
    for (final log in logs) {
      open.remove(log.minutes) ? slots.add((log.minutes, log)) : moved.add(log);
    }
    for (final log in moved) {
      slots.add((log.minutes, log));
      if (open.isEmpty) continue;
      open.remove(
        open.reduce(
          (a, b) => (a - log.minutes).abs() <= (b - log.minutes).abs() ? a : b,
        ),
      );
    }
    return [...slots, for (final minutes in open) (minutes, null)];
  }

  /// Planned doses of [day] by time.
  List<PlannedDose> forDay(DateTime day) {
    final date = day.dateOnly;
    return [
      for (final med in medications)
        for (final (minutes, log) in _slots(med, date))
          PlannedDose(
            medication: med,
            day: date,
            minutes: minutes,
            log: log,
            state: _state(date, minutes, log),
          ),
    ]..sort((a, b) {
      final byTime = a.minutes.compareTo(b.minutes);
      return byTime != 0
          ? byTime
          : a.medication.name.compareTo(b.medication.name);
    });
  }

  DoseState _state(DateTime day, int minutes, DoseLog? log) {
    if (log != null) {
      return log.isTaken ? DoseState.taken : DoseState.skipped;
    }
    if (day.isBefore(now.dateOnly)) return DoseState.missed;
    final at = DateTime(day.year, day.month, day.day, 0, minutes);
    final passed = now.difference(at).inMinutes;
    if (passed < 0) return DoseState.upcoming;
    return passed > graceMinutes ? DoseState.late : DoseState.due;
  }

  /// Doses of [day] that should have been dealt with by now.
  List<PlannedDose> settledOn(DateTime day) => [
    for (final dose in forDay(day))
      if (dose.state != DoseState.upcoming && dose.state != DoseState.due) dose,
  ];

  /// Taken share of settled doses over [days] days ending on [end]; null when
  /// nothing was planned.
  double? adherence({required DateTime end, required int days}) {
    var planned = 0;
    var taken = 0;
    for (var i = 0; i < days; i++) {
      for (final dose in settledOn(
        DateTime(end.year, end.month, end.day - i),
      )) {
        planned++;
        if (dose.state == DoseState.taken) taken++;
      }
    }
    return planned == 0 ? null : taken / planned;
  }

  /// Taken doses that were within the grace period of their planned time.
  double? onTimeShare({required DateTime end, required int days}) {
    var taken = 0;
    var onTime = 0;
    for (var i = 0; i < days; i++) {
      for (final dose in forDay(DateTime(end.year, end.month, end.day - i))) {
        final log = dose.log;
        if (log == null || !log.isTaken) continue;
        taken++;
        if (log.at.difference(dose.at).inMinutes.abs() <= graceMinutes) {
          onTime++;
        }
      }
    }
    return taken == 0 ? null : onTime / taken;
  }

  /// Consecutive days, ending today or yesterday, with every dose taken. Days
  /// without doses are ignored; an unfinished today does not break it.
  int get streak {
    var streak = 0;
    for (var i = 0; i < 365; i++) {
      final day = DateTime(now.year, now.month, now.day - i);
      final doses = forDay(day);
      if (doses.isEmpty) continue;
      final complete = doses.every((d) => d.state == DoseState.taken);
      if (complete) {
        streak++;
      } else if (i > 0 || doses.any((d) => d.state == DoseState.skipped)) {
        break;
      }
    }
    return streak;
  }

  /// First day [med] cannot cover its planned doses, or null when the stock
  /// lasts for a year or the course ends first.
  DateTime? runOutDate(Medication med) {
    var left = med.stock;
    for (var i = 0; i < 366; i++) {
      final day = DateTime(now.year, now.month, now.day + i);
      for (final (_, log) in _slots(med, day)) {
        if (log != null) continue;
        if (left < med.quantity) return day;
        left -= med.quantity;
      }
    }
    return null;
  }

  int? daysLeft(Medication med) {
    final date = runOutDate(med);
    return date == null ? null : daysBetween(now, date);
  }
}

/// How an as-needed medication stands against the limits the user entered.
class AsNeededStatus extends Equatable {
  const AsNeededStatus({
    required this.lastDay,
    this.lastTakenAt,
    this.nextAt,
    this.isLimitReached = false,
  });

  /// Doses in the last 24 hours.
  final int lastDay;
  final DateTime? lastTakenAt;

  /// Earliest time that respects both limits, when that is in the future.
  final DateTime? nextAt;
  final bool isLimitReached;

  @override
  List<Object?> get props => [lastDay, lastTakenAt, nextAt, isLimitReached];
}

AsNeededStatus asNeededStatus(
  Medication med,
  Iterable<DoseLog> logs,
  DateTime now,
) {
  final taken =
      logs
          .where((l) => l.medicationId == med.id && l.isTaken)
          .where((l) => !l.at.isAfter(now))
          .map((l) => l.at)
          .toList()
        ..sort((a, b) => b.compareTo(a));
  final window = now.subtract(const Duration(hours: 24));
  final recent = taken.where((at) => at.isAfter(window)).toList();
  final max = med.maxPerDay;
  final limited = max != null && recent.length >= max;
  DateTime? next;
  if (med.minHoursBetween case final hours? when taken.isNotEmpty) {
    next = taken.first.add(Duration(hours: hours));
  }
  if (limited) {
    final frees = recent[max - 1].add(const Duration(hours: 24));
    if (next == null || frees.isAfter(next)) next = frees;
  }
  return AsNeededStatus(
    lastDay: recent.length,
    lastTakenAt: taken.firstOrNull,
    nextAt: next != null && next.isAfter(now) ? next : null,
    isLimitReached: limited,
  );
}
