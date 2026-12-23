import 'package:medimate/core/core.dart';

import 'care.dart';
import 'dose_book.dart';
import 'medication.dart';

enum AlertKind { late, missed, refill, course, visit }

class CareAlert extends Equatable {
  const CareAlert({
    required this.kind,
    required this.title,
    required this.body,
    required this.at,
    required this.personId,
    required this.targetId,
  });

  final AlertKind kind;
  final String title;
  final String body;
  final DateTime at;
  final String personId;

  /// Medication or visit id, depending on [kind].
  final String targetId;

  @override
  List<Object?> get props => [kind, title, body, at, personId, targetId];
}

/// What needs attention now, plus doses missed in the last week, newest first.
List<CareAlert> buildAlerts({
  required DoseBook book,
  required List<Visit> visits,
  required List<Person> people,
  required int refillDays,
}) {
  final now = book.now;
  String owner(String id) {
    if (id == Person.selfId) return '';
    final person = people.where((p) => p.id == id).firstOrNull;
    return person == null ? '' : '${person.name}: ';
  }

  final alerts = <CareAlert>[];
  for (var i = 0; i < 7; i++) {
    final day = DateTime(now.year, now.month, now.day - i);
    for (final dose in book.forDay(day)) {
      final isLate = dose.state == DoseState.late;
      if (!isLate && dose.state != DoseState.missed) continue;
      final med = dose.medication;
      alerts.add(
        CareAlert(
          kind: isLate ? AlertKind.late : AlertKind.missed,
          title:
              '${owner(med.personId)}${med.name} ${isLate ? 'is late' : 'not recorded'}',
          body: isLate
              ? 'Planned for ${Fmt.time(dose.at)} today'
              : 'Planned for ${Fmt.weekday(dose.at)} at ${Fmt.time(dose.at)}',
          at: dose.at,
          personId: med.personId,
          targetId: med.id,
        ),
      );
    }
  }
  for (final med in book.medications) {
    if (med.isAsNeeded || med.isPaused || med.hasEnded(now)) continue;
    final left = book.daysLeft(med);
    if (left != null && left <= refillDays) {
      alerts.add(
        CareAlert(
          kind: AlertKind.refill,
          title: '${owner(med.personId)}${med.name} is running low',
          body: left == 0
              ? 'Not enough for the rest of today'
              : 'Lasts until ${Fmt.weekday(DateTime(now.year, now.month, now.day + left))}',
          at: now.dateOnly,
          personId: med.personId,
          targetId: med.id,
        ),
      );
    }
    final end = med.endDate;
    if (end != null && daysBetween(now, end) <= 2) {
      alerts.add(
        CareAlert(
          kind: AlertKind.course,
          title: '${owner(med.personId)}${med.name} course is ending',
          body: 'Last day is ${Fmt.weekday(end)}',
          at: now.dateOnly,
          personId: med.personId,
          targetId: med.id,
        ),
      );
    }
  }
  for (final visit in visits) {
    final days = daysBetween(now, visit.at);
    if (visit.at.isAfter(now) && days <= 3) {
      alerts.add(
        CareAlert(
          kind: AlertKind.visit,
          title: '${owner(visit.personId)}${visit.purpose}',
          body: '${Fmt.weekday(visit.at)} at ${Fmt.time(visit.at)}',
          at: now.dateOnly,
          personId: visit.personId,
          targetId: visit.id,
        ),
      );
    }
  }
  return alerts..sort((a, b) => b.at.compareTo(a.at));
}
