import 'dart:math' as math;

import 'package:loanlens/core/core.dart';

import 'money.dart';

/// Terms of a loan being explored or offered.
class Loan extends Entity {
  const Loan({
    required this.id,
    required this.name,
    required this.principal,
    required this.annualRate,
    required this.months,
    this.fee = 0,
    this.interestOnlyMonths = 0,
    this.finalPayment = 0,
  });

  @override
  final String id;
  final String name;
  final double principal;

  /// Nominal yearly interest in percent.
  final double annualRate;
  final int months;

  /// One-off cost paid at the start.
  final double fee;

  /// Months at the start that pay interest without reducing the debt.
  final int interestOnlyMonths;

  /// Lump sum left for the last month, often called a balloon.
  final double finalPayment;

  double get monthlyRate => annualRate / 1200;

  int get repayingMonths => months - interestOnlyMonths;

  /// Level monthly instalment once repayment starts, rounded to cents.
  double get emi {
    if (principal <= 0 || repayingMonths <= 0) return 0;
    if (monthlyRate == 0) {
      return roundCents((principal - finalPayment) / repayingMonths);
    }
    final growth = math.pow(1 + monthlyRate, repayingMonths);
    return roundCents(
      (principal * growth - finalPayment) * monthlyRate / (growth - 1),
    );
  }

  /// Instalment of the first month, lower while only interest is paid.
  double get firstPayment =>
      interestOnlyMonths > 0 ? roundCents(principal * monthlyRate) : emi;

  double get totalInterest => sumMoney(amortise(this).map((r) => r.interest));

  /// Everything paid back, without the fee.
  double get totalPayment => roundCents(principal + totalInterest);

  /// Interest and fee together.
  double get costOfCredit => roundCents(totalInterest + fee);

  Loan copyWith({
    String? id,
    String? name,
    double? principal,
    double? annualRate,
    int? months,
    double? fee,
    int? interestOnlyMonths,
    double? finalPayment,
  }) => Loan(
    id: id ?? this.id,
    name: name ?? this.name,
    principal: principal ?? this.principal,
    annualRate: annualRate ?? this.annualRate,
    months: months ?? this.months,
    fee: fee ?? this.fee,
    interestOnlyMonths: interestOnlyMonths ?? this.interestOnlyMonths,
    finalPayment: finalPayment ?? this.finalPayment,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    principal,
    annualRate,
    months,
    fee,
    interestOnlyMonths,
    finalPayment,
  ];
}

class Instalment {
  const Instalment({
    required this.month,
    required this.principal,
    required this.interest,
    required this.balance,
  });

  final int month;
  final double principal;
  final double interest;
  final double balance;

  double get payment => roundCents(principal + interest);
}

/// Month-by-month repayment in whole cents. [extra] goes to the debt every
/// month and [lumps] adds one-off payments by month number.
List<Instalment> amortise(
  Loan loan, {
  double extra = 0,
  Map<int, double> lumps = const {},
}) {
  final rows = <Instalment>[];
  final emi = loan.emi;
  var balance = roundCents(loan.principal);
  for (var month = 1; month <= loan.months && balance > 0; month++) {
    final interest = roundCents(balance * loan.monthlyRate);
    final scheduled = month <= loan.interestOnlyMonths
        ? 0.0
        : math.max(0.0, emi - interest);
    final paid = month == loan.months
        ? balance
        : roundCents(
            math.min(
              balance,
              scheduled + math.max(0, extra) + (lumps[month] ?? 0),
            ),
          );
    balance = roundCents(balance - paid);
    rows.add(
      Instalment(
        month: month,
        principal: paid,
        interest: interest,
        balance: balance,
      ),
    );
  }
  return rows;
}

/// Effect of paying extra on top of the instalments.
({int monthsSaved, double interestSaved}) extraPaymentSavings(
  Loan loan,
  double extra, {
  Map<int, double> lumps = const {},
}) {
  double interest(List<Instalment> rows) =>
      sumMoney(rows.map((r) => r.interest));
  final base = amortise(loan);
  final faster = amortise(loan, extra: extra, lumps: lumps);
  return (
    monthsSaved: base.length - faster.length,
    interestSaved: roundCents(interest(base) - interest(faster)),
  );
}

/// Yearly cost in percent including the fee: the rate at which the payments
/// are worth exactly the money received.
double effectiveRate(Loan loan) {
  final received = loan.principal - loan.fee;
  if (received <= 0) return double.infinity;
  final payments = amortise(loan).map((r) => r.payment).toList();
  double worth(double rate) {
    var value = 0.0;
    for (final payment in payments.reversed) {
      value = (value + payment) / (1 + rate);
    }
    return value;
  }

  var low = 0.0;
  var high = 1.0;
  if (worth(low) <= received) return 0;
  for (var i = 0; i < 60; i++) {
    final middle = (low + high) / 2;
    worth(middle) > received ? low = middle : high = middle;
  }
  return low * 1200;
}

/// Largest loan a [payment] can carry.
double principalFor({
  required double payment,
  required double annualRate,
  required int months,
}) {
  final rate = annualRate / 1200;
  if (payment <= 0 || months <= 0) return 0;
  if (rate == 0) return roundCents(payment * months);
  return roundCents(payment * (1 - math.pow(1 + rate, -months)) / rate);
}

/// Months needed to clear [principal]; null when [payment] does not even cover
/// the interest.
int? monthsFor({
  required double principal,
  required double annualRate,
  required double payment,
}) {
  final rate = annualRate / 1200;
  if (payment <= 0) return null;
  if (rate == 0) return (principal / payment).ceil();
  if (payment <= principal * rate) return null;
  // The tolerance keeps an exact instalment from rounding up a whole month.
  return (-math.log(1 - principal * rate / payment) / math.log(1 + rate) - 1e-3)
      .ceil();
}

/// Explains why the terms do not make sense, or null when they do.
String? validateTerms(Loan loan) {
  if (loan.interestOnlyMonths >= loan.months) {
    return 'Interest-only months must be shorter than the term';
  }
  if (loan.finalPayment >= loan.principal) {
    return 'The final payment must be smaller than the loan';
  }
  if (loan.fee >= loan.principal) return 'The fee is larger than the loan';
  return null;
}

/// Formats 30 as `2y 6m`.
String formatTerm(int months) {
  final years = months ~/ 12;
  final rest = months % 12;
  return [
    if (years > 0) '${years}y',
    if (rest > 0 || years == 0) '${rest}m',
  ].join(' ');
}

/// Spreadsheet export of a repayment schedule starting in [start].
String scheduleToCsv(List<Instalment> rows, DateTime start) => [
  'Number,Month,Payment,Principal,Interest,Balance',
  for (final r in rows)
    [
      r.month,
      Fmt.pattern('yyyy-MM', addMonths(start, r.month - 1)),
      r.payment.toStringAsFixed(2),
      r.principal.toStringAsFixed(2),
      r.interest.toStringAsFixed(2),
      r.balance.toStringAsFixed(2),
    ].join(','),
].join('\n');
