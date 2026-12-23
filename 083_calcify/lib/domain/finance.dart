import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// Shares of a bill in cents. They always add up to [total]: leftover cents go
/// to the first people.
class TipSplit extends Equatable {
  const TipSplit({
    required this.tip,
    required this.total,
    required this.shares,
  });

  factory TipSplit.of({
    required int billCents,
    required double tipPercent,
    required int people,
    bool roundsUp = false,
  }) {
    final tip = (billCents * tipPercent / 100).round();
    var total = billCents + tip;
    // Rounding up gives everyone a whole amount and the extra to the staff.
    if (roundsUp) total = (total / people / 100).ceil() * 100 * people;
    final base = total ~/ people;
    final extra = total % people;
    return TipSplit(
      tip: total - billCents,
      total: total,
      shares: [for (var i = 0; i < people; i++) base + (i < extra ? 1 : 0)],
    );
  }

  final int tip;
  final int total;
  final List<int> shares;

  @override
  List<Object?> get props => [tip, total, shares];
}

class LoanYear extends Equatable {
  const LoanYear({
    required this.year,
    required this.principal,
    required this.interest,
    required this.balance,
  });

  final int year;
  final int principal;
  final int interest;

  /// Left at the end of the year.
  final int balance;

  @override
  List<Object?> get props => [year, principal, interest, balance];
}

/// Fixed-rate loan repaid monthly, in cents.
class LoanPlan {
  const LoanPlan({
    required this.payment,
    required this.months,
    required this.interest,
    required this.years,
  });

  factory LoanPlan.of({
    required int amountCents,
    required double yearlyRate,
    required int months,
    int extraCents = 0,
  }) {
    final rate = yearlyRate / 1200;
    final payment = rate == 0
        ? (amountCents / months).ceil()
        : (amountCents * rate / (1 - math.pow(1 + rate, -months))).ceil();
    var balance = amountCents;
    var month = 0;
    var totalInterest = 0;
    var yearPrincipal = 0;
    var yearInterest = 0;
    final years = <LoanYear>[];
    while (balance > 0 && month < months) {
      month++;
      final interest = (balance * rate).round();
      final principal = math.min(balance, payment + extraCents - interest);
      balance -= principal;
      totalInterest += interest;
      yearPrincipal += principal;
      yearInterest += interest;
      if (month % 12 == 0 || balance == 0) {
        years.add(
          LoanYear(
            year: (month / 12).ceil(),
            principal: yearPrincipal,
            interest: yearInterest,
            balance: balance,
          ),
        );
        yearPrincipal = 0;
        yearInterest = 0;
      }
    }
    return LoanPlan(
      payment: payment,
      months: month,
      interest: totalInterest,
      years: years,
    );
  }

  final int payment;

  /// Months until the loan is repaid, including any extra payments.
  final int months;
  final int interest;
  final List<LoanYear> years;
}

/// Balance in cents at the end of each year with monthly deposits and monthly
/// compounding.
List<int> savingsGrowth({
  required int startCents,
  required int monthlyCents,
  required double yearlyRate,
  required int years,
}) {
  final rate = yearlyRate / 1200;
  var balance = startCents.toDouble();
  return [
    startCents,
    for (var year = 1; year <= years; year++)
      () {
        for (var month = 0; month < 12; month++) {
          balance = balance * (1 + rate) + monthlyCents;
        }
        return balance.round();
      }(),
  ];
}

/// Price after a discount, then tax, in cents.
({int saved, int tax, int total}) salePrice({
  required int priceCents,
  required double discountPercent,
  required double taxPercent,
}) {
  final saved = (priceCents * discountPercent / 100).round();
  final tax = ((priceCents - saved) * taxPercent / 100).round();
  return (saved: saved, tax: tax, total: priceCents - saved + tax);
}
