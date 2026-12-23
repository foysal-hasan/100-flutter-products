import 'dart:math' as math;

import 'package:propertypro/core/core.dart';

/// Loan assumptions and household money of the buyer, in whole dollars.
class BuyerProfile extends Equatable {
  const BuyerProfile({
    this.income = 12500,
    this.debts = 450,
    this.savings = 140000,
    this.rate = 5.5,
    this.years = 30,
  });

  /// Gross household income a month.
  final int income;

  /// Other loan and card payments a month.
  final int debts;
  final int savings;

  /// Yearly interest in percent.
  final double rate;
  final int years;

  BuyerProfile copyWith({
    int? income,
    int? debts,
    int? savings,
    double? rate,
    int? years,
  }) => BuyerProfile(
    income: income ?? this.income,
    debts: debts ?? this.debts,
    savings: savings ?? this.savings,
    rate: rate ?? this.rate,
    years: years ?? this.years,
  );

  @override
  List<Object?> get props => [income, debts, savings, rate, years];
}

/// Fixed-rate monthly repayment. [annualRate] of 6 means 6%.
double monthlyPayment({
  required double principal,
  required double annualRate,
  required int years,
}) {
  final months = years * 12;
  if (principal <= 0 || months <= 0) return 0;
  final rate = annualRate / 1200;
  if (rate == 0) return principal / months;
  return principal * rate / (1 - math.pow(1 + rate, -months));
}

/// Everything a home costs each month.
class MonthlyCost {
  MonthlyCost({
    required int price,
    required int deposit,
    required double rate,
    required int years,
    this.fee = 0,
  }) : loan = math.max(0, price - deposit),
       repayment = monthlyPayment(
         principal: math.max(0, price - deposit).toDouble(),
         annualRate: rate,
         years: years,
       ),
       tax = price * taxRate / 12,
       insurance = price * insuranceRate / 12,
       _months = years * 12;

  /// Yearly property tax and insurance as a share of the price.
  static const taxRate = 0.011;
  static const insuranceRate = 0.0035;

  final int loan;
  final double repayment;
  final double tax;
  final double insurance;
  final int fee;
  final int _months;

  double get total => repayment + tax + insurance + fee;
  double get totalInterest => math.max(0, repayment * _months - loan);
}

/// The dearest home within common lending limits: housing up to 28% of income,
/// and housing plus debts up to 36%.
int maxHomePrice(BuyerProfile p) {
  final budget = math.min(p.income * 0.28, p.income * 0.36 - p.debts);
  if (budget <= 0) return 0;
  const running = (MonthlyCost.taxRate + MonthlyCost.insuranceRate) / 12;
  final perDollar = monthlyPayment(
    principal: 1,
    annualRate: p.rate,
    years: p.years,
  );
  final withLoan = (budget + perDollar * p.savings) / (perDollar + running);
  final price = withLoan > p.savings
      ? withLoan
      // Savings cover the home; running costs are the only limit.
      : math.min(p.savings.toDouble(), budget / running);
  return price ~/ 1000 * 1000;
}

class YearBalance extends Equatable {
  const YearBalance(this.year, this.principal, this.interest, this.balance);

  final int year;
  final double principal;
  final double interest;
  final double balance;

  @override
  List<Object?> get props => [year, principal, interest, balance];
}

/// Yearly repayment plan. [extra] is paid on top each month and shortens it.
List<YearBalance> amortisation({
  required double principal,
  required double annualRate,
  required int years,
  double extra = 0,
}) {
  final payment =
      monthlyPayment(
        principal: principal,
        annualRate: annualRate,
        years: years,
      ) +
      extra;
  final rate = annualRate / 1200;
  final result = <YearBalance>[];
  var balance = principal;
  for (var year = 1; year <= years && balance > 0.005; year++) {
    var paid = 0.0;
    var interest = 0.0;
    for (var m = 0; m < 12 && balance > 0.005; m++) {
      final due = balance * rate;
      final part = math.min(balance, payment - due);
      balance -= part;
      paid += part;
      interest += due;
    }
    result.add(YearBalance(year, paid, interest, math.max(0, balance)));
  }
  return result;
}
