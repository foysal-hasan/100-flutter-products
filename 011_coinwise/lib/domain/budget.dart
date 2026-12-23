import 'package:coinwise/core/core.dart';

import 'ledger.dart';
import 'money.dart';
import 'period.dart';

/// Spending limit of one category per period.
class Budget extends Entity {
  const Budget({
    required this.id,
    required this.categoryId,
    required this.limit,
    this.alertAt = 0.8,
    this.rollover = false,
  });

  @override
  final String id;
  final String categoryId;
  final double limit;

  /// Share of the limit that triggers a warning.
  final double alertAt;

  /// Adds what was left last period to this period's limit.
  final bool rollover;

  @override
  List<Object?> get props => [id, categoryId, limit, alertAt, rollover];
}

enum BudgetLevel { onTrack, warning, over }

/// How a [Budget] is doing in one period.
class BudgetStatus {
  const BudgetStatus({
    required this.budget,
    required this.spent,
    required this.carried,
    required this.daysLeft,
  });

  factory BudgetStatus.of(
    Budget budget,
    Ledger ledger,
    Period period,
    DateTime now,
  ) {
    double spentIn(Period p) => ledger
        .within(p)
        .where((e) => e.categoryId == budget.categoryId)
        .expense;
    final left = budget.limit - spentIn(period.shift(-1));
    return BudgetStatus(
      budget: budget,
      spent: spentIn(period),
      carried: budget.rollover && left > 0 ? cents(left) : 0,
      daysLeft: period.remainingDays(now),
    );
  }

  final Budget budget;
  final double spent;
  final double carried;
  final int daysLeft;

  double get available => cents(budget.limit + carried);
  double get remaining => cents(available - spent);
  double get ratio => available <= 0 ? 1 : spent / available;

  BudgetLevel get level => remaining < 0
      ? BudgetLevel.over
      : ratio >= budget.alertAt
      ? BudgetLevel.warning
      : BudgetLevel.onTrack;

  /// What can be spent each remaining day without going over.
  double get dailyAllowance =>
      daysLeft == 0 || remaining <= 0 ? 0 : cents(remaining / daysLeft);
}
