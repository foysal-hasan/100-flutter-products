import 'budget.dart';
import 'envelope.dart';
import 'money.dart';
import 'spend.dart';

class PayeeStats {
  const PayeeStats(this.name, this.spends);

  final String name;

  /// Newest first.
  final List<Spend> spends;

  double get total => sumMoney(spends.map((s) => s.amount));
  double get average => roundCents(total / spends.length);
}

/// Spending grouped by payee, ignoring case, largest total first.
List<PayeeStats> payeeStats(Iterable<Spend> spends) {
  final groups = <String, List<Spend>>{};
  for (final spend in spends) {
    groups.putIfAbsent(spend.payee.trim().toLowerCase(), () => []).add(spend);
  }
  return [
    for (final group in groups.values)
      PayeeStats(
        group.first.payee.trim(),
        group..sort((a, b) => b.date.compareTo(a.date)),
      ),
  ]..sort((a, b) => b.total.compareTo(a.total));
}

/// Total spent in each of the last [count] months up to [month], leaving out
/// months before the budget existed.
List<(DateTime, double)> spendingTrend(
  BudgetBook book,
  DateTime month, {
  int count = 6,
  String? envelopeId,
}) {
  final first = book.firstMonth ?? monthOf(month);
  return [
    for (var ago = count - 1; ago >= 0; ago--)
      if (addMonths(month, -ago) case final m when !m.isBefore(first))
        (
          m,
          envelopeId == null
              ? book.month(m).spent
              : book.month(m).of(envelopeId)?.spent ?? 0,
        ),
  ];
}

Map<EnvelopeGroup, double> spentByGroup(MonthBudget month) => {
  for (final group in EnvelopeGroup.values)
    group: sumMoney(
      month.statuses
          .where((s) => s.envelope.group == group)
          .map((s) => s.spent),
    ),
};

/// How a finished or running month compares with its plan.
class MonthReview {
  MonthReview(BudgetBook book, DateTime month)
    : budget = book.month(month),
      previousSpent = book.month(addMonths(month, -1)).spent;

  final MonthBudget budget;
  final double previousSpent;

  double get kept => roundCents(budget.income - budget.spent);

  double get savingsRate => budget.income <= 0 ? 0 : kept / budget.income;

  /// Relative change against the month before; null without a baseline.
  double? get change => previousSpent <= 0
      ? null
      : (budget.spent - previousSpent) / previousSpent;

  List<EnvelopeStatus> get overspent =>
      budget.statuses.where((s) => s.available < 0).toList()
        ..sort((a, b) => a.available.compareTo(b.available));

  /// Envelopes with the most money left from this month's funding.
  List<EnvelopeStatus> get wins =>
      (budget.statuses
              .where((s) => s.spent > 0 && s.available > 0 && s.usedRatio < 0.8)
              .toList()
            ..sort((a, b) => b.available.compareTo(a.available)))
          .take(3)
          .toList();
}

/// Month-end estimate at the current daily pace. Bills are lumpy, so the
/// estimate never drops below what is already spent.
double projectedSpend(double spent, DateTime now) =>
    roundCents(spent / now.day * daysInMonth(now));
