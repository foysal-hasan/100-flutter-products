import 'package:coinwise/core/core.dart';

import 'books.dart';
import 'budget.dart';
import 'period.dart';

enum AlertKind {
  budgetOver,
  budgetWarning,
  billOverdue,
  billDue,
  lowBalance,
  largeExpense,
}

/// Something that needs attention. Ids are stable per event, so reading one
/// keeps it read until the event happens again.
class MoneyAlert extends Equatable {
  const MoneyAlert({
    required this.id,
    required this.kind,
    required this.date,
    required this.subject,
    required this.targetId,
    this.amount = 0,
    this.days = 0,
  });

  final String id;
  final AlertKind kind;
  final DateTime date;

  /// Category, bill, account or merchant name.
  final String subject;

  /// Budget category, rule, wallet or entry id, depending on [kind].
  final String targetId;
  final double amount;
  final int days;

  @override
  List<Object?> get props => [id, kind, date, subject, targetId, amount, days];
}

/// Derives alerts from the books, newest first.
List<MoneyAlert> buildAlerts(
  Books books, {
  required DateTime now,
  required Period period,
  double lowBalance = 200,
  int billNoticeDays = 3,
}) {
  final stamp = '${period.start.year}-${period.start.month}';
  final today = now.dateOnly;
  final alerts = <MoneyAlert>[
    for (final s in books.budgetStatuses(period, now))
      if (s.level != BudgetLevel.onTrack)
        MoneyAlert(
          id: '${s.level.name}-${s.budget.id}-$stamp',
          kind: s.level == BudgetLevel.over
              ? AlertKind.budgetOver
              : AlertKind.budgetWarning,
          date: today,
          subject: books.category(s.budget.categoryId).name,
          targetId: s.budget.categoryId,
          amount: s.remaining.abs(),
          days: s.daysLeft,
        ),
    for (final r in books.schedule)
      if (r.daysUntilDue(now) <= billNoticeDays)
        MoneyAlert(
          id: 'due-${r.id}-${r.nextDue.toIso8601String()}',
          kind: r.daysUntilDue(now) < 0
              ? AlertKind.billOverdue
              : AlertKind.billDue,
          date: r.nextDue.isBefore(today) ? r.nextDue : today,
          subject: r.title,
          targetId: r.id,
          amount: r.amount,
          days: r.daysUntilDue(now),
        ),
    for (final w in books.activeWallets)
      if (!w.isCredit && books.balance(w) < lowBalance)
        MoneyAlert(
          id: 'low-${w.id}-$stamp',
          kind: AlertKind.lowBalance,
          date: today,
          subject: w.name,
          targetId: w.id,
          amount: books.balance(w),
        ),
    ..._largeExpenses(books, now),
  ];
  return alerts..sort((a, b) => b.date.compareTo(a.date));
}

/// One-off expenses of the last 14 days that are at least 100 and three times
/// the usual size for their category.
Iterable<MoneyAlert> _largeExpenses(Books books, DateTime now) sync* {
  final recent = now.subtract(const Duration(days: 14));
  final history = now.subtract(const Duration(days: 120));
  for (final e in books.entries) {
    if (e.isIncome || e.ruleId != null || e.amount < 100) continue;
    if (e.date.isBefore(recent)) continue;
    final past = [
      for (final o in books.entries)
        if (o.categoryId == e.categoryId &&
            o.date.isAfter(history) &&
            o.date.isBefore(recent))
          o.amount,
    ]..sort();
    if (past.length < 4) continue;
    if (e.amount >= past[past.length ~/ 2] * 3) {
      yield MoneyAlert(
        id: 'large-${e.id}',
        kind: AlertKind.largeExpense,
        date: e.date,
        subject: e.title,
        targetId: e.id,
        amount: e.amount,
      );
    }
  }
}
