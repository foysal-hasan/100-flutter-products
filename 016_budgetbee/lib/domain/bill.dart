import 'dart:math' as math;

import 'package:budgetbee/core/core.dart';

import 'money.dart';
import 'spend.dart';

enum Cadence {
  weekly('Every week', 52),
  fortnightly('Every 2 weeks', 26),
  monthly('Every month', 12),
  quarterly('Every 3 months', 4),
  yearly('Every year', 1);

  const Cadence(this.label, this.perYear);

  final String label;
  final int perYear;
}

/// A repeating payment funded by an envelope.
class Bill extends Entity {
  const Bill({
    required this.id,
    required this.name,
    required this.envelopeId,
    required this.amount,
    required this.cadence,
    required this.nextDue,
    required this.anchorDay,
    this.paused = false,
  });

  @override
  final String id;
  final String name;
  final String envelopeId;
  final double amount;
  final Cadence cadence;
  final DateTime nextDue;

  /// Preferred day of the month, so a bill on the 31st returns to the 31st
  /// after a short month.
  final int anchorDay;
  final bool paused;

  double get monthlyCost => roundCents(amount * cadence.perYear / 12);

  bool isOverdue(DateTime now) => !paused && daysBetween(now, nextDue) < 0;

  DateTime dueAfter(DateTime due) => switch (cadence) {
    Cadence.weekly => DateTime(due.year, due.month, due.day + 7),
    Cadence.fortnightly => DateTime(due.year, due.month, due.day + 14),
    Cadence.monthly => _monthsLater(due, 1),
    Cadence.quarterly => _monthsLater(due, 3),
    Cadence.yearly => _monthsLater(due, 12),
  };

  DateTime _monthsLater(DateTime due, int count) {
    final month = addMonths(due, count);
    return DateTime(
      month.year,
      month.month,
      math.min(anchorDay, daysInMonth(month)),
    );
  }

  /// Due dates from [nextDue] up to and including [until].
  List<DateTime> occurrencesUntil(DateTime until) {
    final dates = <DateTime>[];
    if (paused) return dates;
    for (
      var due = nextDue.dateOnly;
      !due.isAfter(until.dateOnly);
      due = dueAfter(due)
    ) {
      dates.add(due);
    }
    return dates;
  }

  Bill advanced() => copyWith(nextDue: dueAfter(nextDue));

  /// The expense created when this bill is paid.
  Spend payment(String id, DateTime on) => Spend(
    id: id,
    payee: name,
    date: on,
    splits: [SpendPart(envelopeId, amount)],
    memo: 'Bill due ${Fmt.dayMonth(nextDue)}',
    billId: this.id,
  );

  Bill copyWith({DateTime? nextDue, bool? paused}) => Bill(
    id: id,
    name: name,
    envelopeId: envelopeId,
    amount: amount,
    cadence: cadence,
    nextDue: nextDue ?? this.nextDue,
    anchorDay: anchorDay,
    paused: paused ?? this.paused,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    envelopeId,
    amount,
    cadence,
    nextDue,
    anchorDay,
    paused,
  ];
}

/// What [bills] still take from [envelopeId] before the month of [now] ends.
double upcomingFor(String envelopeId, List<Bill> bills, DateTime now) {
  final end = DateTime(now.year, now.month + 1, 0);
  return sumMoney(
    bills
        .where((b) => b.envelopeId == envelopeId)
        .map((b) => b.amount * b.occurrencesUntil(end).length),
  );
}
