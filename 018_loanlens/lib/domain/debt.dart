import 'dart:math' as math;

import 'package:loanlens/core/core.dart';

import 'money.dart';

enum DebtKind {
  home('Home', 0xFF0E7490),
  car('Car', 0xFF4F6BED),
  student('Study', 0xFF8E4EC6),
  personal('Personal', 0xFFE0662F),
  card('Credit card', 0xFFD6336C);

  const DebtKind(this.label, this.color);

  final String label;
  final int color;
}

class RateChange extends Equatable {
  const RateChange(this.from, this.annualRate);

  final DateTime from;
  final double annualRate;

  @override
  List<Object?> get props => [from, annualRate];
}

/// A loan the user is paying off. Balances are derived from [DebtPayment]s.
class Debt extends Entity {
  const Debt({
    required this.id,
    required this.name,
    required this.lender,
    required this.kind,
    required this.openingBalance,
    required this.annualRate,
    required this.payment,
    required this.firstDue,
    this.original,
    this.rateChanges = const [],
  });

  @override
  final String id;
  final String name;
  final String lender;
  final DebtKind kind;

  /// Owed when tracking began.
  final double openingBalance;
  final double annualRate;

  /// Agreed monthly instalment.
  final double payment;

  /// First instalment tracked here; its day repeats every month.
  final DateTime firstDue;

  /// Amount borrowed at the very start, when known.
  final double? original;
  final List<RateChange> rateChanges;

  double rateOn(DateTime date) {
    var rate = annualRate;
    for (final change in [
      ...rateChanges,
    ]..sort((a, b) => a.from.compareTo(b.from))) {
      if (!change.from.dateOnly.isAfter(date.dateOnly)) {
        rate = change.annualRate;
      }
    }
    return rate;
  }

  /// Due date of instalment [index], counted from zero.
  DateTime dueDate(int index) {
    final month = addMonths(firstDue, index);
    return DateTime(
      month.year,
      month.month,
      math.min(firstDue.day, daysInMonth(month)),
    );
  }

  Debt withRate(RateChange change) => Debt(
    id: id,
    name: name,
    lender: lender,
    kind: kind,
    openingBalance: openingBalance,
    annualRate: annualRate,
    payment: payment,
    firstDue: firstDue,
    original: original,
    rateChanges: [
      ...rateChanges.where((c) => !c.from.isSameDay(change.from)),
      change,
    ],
  );

  @override
  List<Object?> get props => [
    id,
    name,
    lender,
    kind,
    openingBalance,
    annualRate,
    payment,
    firstDue,
    original,
    rateChanges,
  ];
}

class DebtPayment extends Entity {
  const DebtPayment({
    required this.id,
    required this.debtId,
    required this.amount,
    required this.date,
    this.isExtra = false,
  });

  @override
  final String id;
  final String debtId;
  final double amount;
  final DateTime date;

  /// Extra payments reduce the debt only and do not replace an instalment.
  final bool isExtra;

  @override
  List<Object?> get props => [id, debtId, amount, date, isExtra];
}

/// A payment split into interest and principal.
class LedgerRow {
  const LedgerRow(this.payment, this.interest, this.balance);

  final DebtPayment payment;
  final double interest;
  final double balance;

  double get principal => roundCents(payment.amount - interest);
}

/// Position of a [debt] after replaying its payments.
class DebtView {
  DebtView(this.debt, List<DebtPayment> all, this.now) {
    final own = all.where((p) => p.debtId == debt.id).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    var balance = roundCents(debt.openingBalance);
    for (final payment in own) {
      final interest = payment.isExtra
          ? 0.0
          : roundCents(balance * debt.rateOn(payment.date) / 1200);
      balance = roundCents(balance + interest - payment.amount);
      if (!payment.isExtra) _regular++;
      ledger.add(LedgerRow(payment, interest, balance));
    }
    this.balance = math.max(0, balance);
  }

  final Debt debt;
  final DateTime now;
  final List<LedgerRow> ledger = [];
  late final double balance;
  int _regular = 0;

  double get rate => debt.rateOn(now);

  bool get isPaidOff => balance <= 0;

  double get interestDue => roundCents(balance * rate / 1200);

  /// Amount of the next instalment, smaller at the very end.
  double get nextAmount =>
      math.min(debt.payment, roundCents(balance + interestDue));

  DateTime? get nextDue => isPaidOff ? null : debt.dueDate(_regular);

  int? get daysUntilDue => nextDue == null ? null : daysBetween(now, nextDue!);

  bool get isOverdue => (daysUntilDue ?? 0) < 0;

  double get interestPaid => sumMoney(ledger.map((r) => r.interest));

  double get start => debt.original ?? debt.openingBalance;

  double get progress =>
      start <= 0 ? 1 : ((start - balance) / start).clamp(0.0, 1.0);

  /// Instalments left at the agreed payment; null when it never ends.
  int? get monthsLeft {
    var left = balance;
    final monthly = rate / 1200;
    for (var month = 0; month <= 1200; month++) {
      if (left <= 0) return month;
      final interest = roundCents(left * monthly);
      if (debt.payment <= interest) return null;
      left = roundCents(left + interest - debt.payment);
    }
    return null;
  }

  DateTime? get debtFreeOn {
    final months = monthsLeft;
    if (months == null || nextDue == null) return null;
    return debt.dueDate(_regular + months - 1);
  }

  /// Checks a new payment; regular ones must cover the interest.
  String? validatePayment(double amount, {required bool isExtra}) {
    final most = isExtra ? balance : roundCents(balance + interestDue);
    if (amount <= 0) return 'Enter an amount above zero';
    if (amount > most) return '${most.toStringAsFixed(2)} clears this loan';
    if (!isExtra && amount < interestDue) {
      return 'At least ${interestDue.toStringAsFixed(2)} covers the interest';
    }
    return null;
  }
}

/// One expected instalment.
typedef Due = ({Debt debt, DateTime date, double amount});

/// Instalments expected through [until], oldest first.
List<Due> upcomingDues(List<DebtView> debts, DateTime until) => [
  for (final view in debts)
    if (!view.isPaidOff) ..._dues(view, until),
]..sort((a, b) => a.date.compareTo(b.date));

Iterable<Due> _dues(DebtView view, DateTime until) sync* {
  var left = view.balance;
  for (var i = view._regular; left > 0; i++) {
    final date = view.debt.dueDate(i);
    if (date.isAfter(until)) return;
    final interest = roundCents(left * view.debt.rateOn(date) / 1200);
    final amount = math.min(view.debt.payment, roundCents(left + interest));
    yield (debt: view.debt, date: date, amount: amount);
    left = roundCents(left + interest - amount);
  }
}
