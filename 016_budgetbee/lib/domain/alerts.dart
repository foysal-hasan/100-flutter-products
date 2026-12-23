import 'package:budgetbee/core/core.dart';

import 'bill.dart';
import 'budget.dart';
import 'money.dart';

enum AlertKind { overAssigned, overspent, billDue, shortfall, low, unassigned }

/// Something in the budget that needs attention.
class BudgetAlert extends Equatable {
  const BudgetAlert({
    required this.id,
    required this.kind,
    required this.subject,
    this.amount = 0,
    this.days = 0,
    this.envelopeId,
    this.billId,
  });

  /// Changes when the situation changes, so a dismissed alert can return.
  final String id;
  final AlertKind kind;
  final String subject;
  final double amount;

  /// Days until a bill is due; negative when overdue.
  final int days;
  final String? envelopeId;
  final String? billId;

  bool get isUrgent => kind.index <= AlertKind.overspent.index || days < 0;

  @override
  List<Object?> get props => [
    id,
    kind,
    subject,
    amount,
    days,
    envelopeId,
    billId,
  ];
}

/// Current alerts, most urgent first.
List<BudgetAlert> budgetAlerts(
  MonthBudget budget,
  List<Bill> bills,
  DateTime now, {
  double lowAt = 0.8,
  int dueSoonDays = 3,
}) {
  final tag = '${budget.month.year}-${budget.month.month}';
  final pool = budget.readyToAssign;
  return [
    if (pool < 0)
      BudgetAlert(
        id: 'over-$tag-$pool',
        kind: AlertKind.overAssigned,
        subject: 'Budget',
        amount: -pool,
      ),
    if (pool > 0)
      BudgetAlert(
        id: 'pool-$tag-$pool',
        kind: AlertKind.unassigned,
        subject: 'Budget',
        amount: pool,
      ),
    for (final status in budget.active) ...[
      if (status.health(lowAt: lowAt) == EnvelopeHealth.overspent)
        BudgetAlert(
          id: 'spent-$tag-${status.envelope.id}-${status.available}',
          kind: AlertKind.overspent,
          subject: status.envelope.name,
          amount: -status.available,
          envelopeId: status.envelope.id,
        )
      else ...[
        if (_shortfall(status, bills, now) case final short when short > 0)
          BudgetAlert(
            id: 'short-$tag-${status.envelope.id}-$short',
            kind: AlertKind.shortfall,
            subject: status.envelope.name,
            amount: short,
            envelopeId: status.envelope.id,
          ),
        // An envelope emptied exactly, such as paid rent, needs no warning.
        if (status.available > 0 &&
            status.health(lowAt: lowAt) == EnvelopeHealth.low)
          BudgetAlert(
            id: 'low-$tag-${status.envelope.id}',
            kind: AlertKind.low,
            subject: status.envelope.name,
            amount: status.available,
            envelopeId: status.envelope.id,
          ),
      ],
    ],
    for (final bill in bills)
      if (!bill.paused && daysBetween(now, bill.nextDue) <= dueSoonDays)
        BudgetAlert(
          id: 'bill-${bill.id}-${bill.nextDue.toIso8601String()}',
          kind: AlertKind.billDue,
          subject: bill.name,
          amount: bill.amount,
          days: daysBetween(now, bill.nextDue),
          billId: bill.id,
        ),
  ]..sort((a, b) {
    if (a.isUrgent != b.isUrgent) return a.isUrgent ? -1 : 1;
    final kind = a.kind.index.compareTo(b.kind.index);
    return kind != 0 ? kind : a.days.compareTo(b.days);
  });
}

double _shortfall(EnvelopeStatus status, List<Bill> bills, DateTime now) =>
    roundCents(upcomingFor(status.envelope.id, bills, now) - status.available);
