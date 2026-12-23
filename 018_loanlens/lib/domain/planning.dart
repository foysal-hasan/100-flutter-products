import 'dart:math' as math;

import 'debt.dart';
import 'loan.dart';
import 'money.dart';

enum PayoffStrategy {
  avalanche('Highest rate first', 'Costs the least interest'),
  snowball('Smallest balance first', 'Clears the first loan soonest');

  const PayoffStrategy(this.label, this.benefit);

  final String label;
  final String benefit;
}

/// When one debt disappears in a payoff plan.
typedef PlanStep = ({Debt debt, int months, double interest});

class PayoffPlan {
  const PayoffPlan({
    required this.steps,
    required this.months,
    required this.interest,
    required this.balances,
  });

  /// In the order the debts are cleared.
  final List<PlanStep> steps;
  final int months;
  final double interest;

  /// Total debt after each month, starting with today.
  final List<double> balances;
}

/// Simulates paying every instalment plus [extra] a month, always aimed at one
/// debt. Instalments of cleared debts join the extra money. Without a
/// [strategy] each loan simply runs its course. Null when a loan never ends.
PayoffPlan? planPayoff(
  List<DebtView> debts, {
  double extra = 0,
  PayoffStrategy? strategy,
}) {
  final open = debts.where((d) => !d.isPaidOff).toList();
  if (open.isEmpty) return null;
  open.sort(
    (a, b) => strategy == PayoffStrategy.snowball
        ? a.balance.compareTo(b.balance)
        : b.rate.compareTo(a.rate),
  );
  final left = {for (final d in open) d.debt.id: d.balance};
  final paidInterest = {for (final d in open) d.debt.id: 0.0};
  final steps = <PlanStep>[];
  final balances = [sumMoney(left.values)];
  for (var month = 1; month <= 1200; month++) {
    var pool = strategy == null ? 0.0 : extra;
    for (final view in open) {
      final id = view.debt.id;
      final balance = left[id]!;
      if (balance <= 0) {
        if (strategy != null) pool += view.debt.payment;
        continue;
      }
      final interest = roundCents(balance * view.rate / 1200);
      paidInterest[id] = roundCents(paidInterest[id]! + interest);
      final payment = math.min(view.debt.payment, balance + interest);
      if (strategy != null) pool += view.debt.payment - payment;
      left[id] = roundCents(balance + interest - payment);
    }
    for (final view in open) {
      final id = view.debt.id;
      final pay = math.min(pool, left[id]!);
      pool -= pay;
      left[id] = roundCents(left[id]! - pay);
      if (left[id]! <= 0 && !steps.any((s) => s.debt.id == id)) {
        steps.add((
          debt: view.debt,
          months: month,
          interest: paidInterest[id]!,
        ));
      }
    }
    final total = sumMoney(left.values);
    balances.add(total);
    if (total <= 0) {
      return PayoffPlan(
        steps: steps,
        months: month,
        interest: sumMoney(paidInterest.values),
        balances: balances,
      );
    }
  }
  return null;
}

/// Compares keeping a loan with replacing it.
class Refinance {
  Refinance({required this.current, required this.offer});

  /// The remaining balance on today's terms.
  final Loan current;

  /// The same balance on new terms, with the switching cost as fee.
  final Loan offer;

  double get monthlySaving => roundCents(current.emi - offer.emi);

  /// Interest and fees saved over both full terms; negative when it costs more.
  double get lifetimeSaving =>
      roundCents(current.costOfCredit - offer.costOfCredit);

  /// First month in which the new loan has cost less in interest and fees.
  late final int? breakEvenMonth = () {
    final before = amortise(current);
    final after = amortise(offer);
    var oldCost = 0.0;
    var newCost = offer.fee;
    for (var i = 0; i < math.max(before.length, after.length); i++) {
      if (i < before.length) oldCost += before[i].interest;
      if (i < after.length) newCost += after[i].interest;
      if (roundCents(newCost) < roundCents(oldCost)) return i + 1;
    }
    return null;
  }();
}

/// How large a home loan an income supports.
class Affordability {
  const Affordability({
    required this.monthlyIncome,
    required this.otherDebts,
    required this.savings,
    required this.annualRate,
    required this.months,
    required this.share,
  });

  final double monthlyIncome;

  /// Monthly instalments already running.
  final double otherDebts;
  final double savings;
  final double annualRate;
  final int months;

  /// Largest part of the income that may go to all debts, for example 0.36.
  final double share;

  double get payment =>
      math.max(0, roundCents(monthlyIncome * share - otherDebts));

  double get loan =>
      principalFor(payment: payment, annualRate: annualRate, months: months);

  double get price => roundCents(loan + savings);

  double get downPaymentShare => price <= 0 ? 0 : savings / price;

  Loan toLoan() => Loan(
    id: 'draft',
    name: 'My loan',
    principal: loan,
    annualRate: annualRate,
    months: months,
  );
}
