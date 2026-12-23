import 'dart:math' as math;

import 'package:invoicely/core/core.dart';

import 'document.dart';
import 'invoice.dart';
import 'money.dart';

enum Cadence {
  monthly('Every month', 1),
  quarterly('Every quarter', 3),
  yearly('Every year', 12);

  const Cadence(this.label, this.months);

  final String label;
  final int months;
}

/// Template that produces the same invoice on a schedule.
class RecurringInvoice extends Entity {
  const RecurringInvoice({
    required this.id,
    required this.title,
    required this.clientId,
    required this.totals,
    required this.cadence,
    required this.nextOn,
    required this.anchorDay,
    this.termDays = 14,
    this.paused = false,
  });

  @override
  final String id;
  final String title;
  final String clientId;
  final Totals totals;
  final Cadence cadence;
  final DateTime nextOn;

  /// Preferred day, kept across short months.
  final int anchorDay;
  final int termDays;
  final bool paused;

  bool isReady(DateTime now) => !paused && daysBetween(nextOn, now) >= 0;

  double get yearlyValue => roundCents(totals.total * 12 / cadence.months);

  DateTime get following {
    final month = addMonths(nextOn, cadence.months);
    return DateTime(
      month.year,
      month.month,
      math.min(anchorDay, daysInMonth(month)),
    );
  }

  RecurringInvoice copyWith({DateTime? nextOn, bool? paused}) =>
      RecurringInvoice(
        id: id,
        title: title,
        clientId: clientId,
        totals: totals,
        cadence: cadence,
        nextOn: nextOn ?? this.nextOn,
        anchorDay: anchorDay,
        termDays: termDays,
        paused: paused ?? this.paused,
      );

  /// All drafts due by [now], one per missed period, and the moved schedule.
  ({List<Invoice> invoices, RecurringInvoice schedule}) generate(
    DateTime now, {
    required int firstNumber,
    required String Function() newId,
  }) {
    var schedule = this;
    final invoices = <Invoice>[];
    while (schedule.isReady(now)) {
      final issued = schedule.nextOn;
      invoices.add(
        Invoice(
          id: newId(),
          number: firstNumber + invoices.length,
          clientId: clientId,
          totals: totals,
          issued: issued,
          due: DateTime(issued.year, issued.month, issued.day + termDays),
          note: title,
          recurringId: id,
        ),
      );
      schedule = schedule.copyWith(nextOn: schedule.following);
    }
    return (invoices: invoices, schedule: schedule);
  }

  @override
  List<Object?> get props => [
    id,
    title,
    clientId,
    totals,
    cadence,
    nextOn,
    anchorDay,
    termDays,
    paused,
  ];
}
