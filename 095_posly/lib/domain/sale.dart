import 'package:posly/core/core.dart';

import 'ticket.dart';

enum PaymentMethod {
  cash('Cash', Icons.payments_outlined),
  card('Card', Icons.credit_card_rounded),
  voucher('Voucher', Icons.redeem_outlined);

  const PaymentMethod(this.label, this.icon);

  final String label;
  final IconData icon;
}

class Payment extends Equatable {
  const Payment({
    required this.method,
    required this.cents,
    int? tenderedCents,
    this.tipCents = 0,
  }) : tenderedCents = tenderedCents ?? cents;

  final PaymentMethod method;

  /// Part of the total this payment covers, without the tip.
  final int cents;

  /// Money handed over; above [cents] only for cash.
  final int tenderedCents;
  final int tipCents;

  int get changeCents => tenderedCents - cents;

  @override
  List<Object?> get props => [method, cents, tenderedCents, tipCents];
}

/// Collects one or more payments until the total is covered.
class PaymentPlan extends Equatable {
  const PaymentPlan(this.totalCents, [this.payments = const []]);

  final int totalCents;
  final List<Payment> payments;

  int get paidCents => payments.fold(0, (sum, p) => sum + p.cents);
  int get dueCents => totalCents - paidCents;
  int get changeCents => payments.fold(0, (sum, p) => sum + p.changeCents);
  bool get isComplete => dueCents == 0;

  /// Adds a payment of [tendered] cents. Only cash can exceed the amount due;
  /// the rest is change. Returns null when the amount is not acceptable.
  PaymentPlan? pay(PaymentMethod method, int tendered, {int tip = 0}) {
    if (isComplete || tendered <= 0) return null;
    if (tip < 0 || tip > 0 && method != PaymentMethod.card) return null;
    if (method != PaymentMethod.cash && tendered > dueCents) return null;
    return PaymentPlan(totalCents, [
      ...payments,
      Payment(
        method: method,
        cents: tendered > dueCents ? dueCents : tendered,
        tenderedCents: tendered,
        tipCents: tip,
      ),
    ]);
  }

  @override
  List<Object?> get props => [totalCents, payments];
}

class Refund extends Equatable {
  const Refund({
    required this.units,
    required this.cents,
    required this.method,
    required this.reason,
    required this.staff,
    required this.at,
  });

  /// Returned units per line key.
  final Map<String, int> units;
  final int cents;
  final PaymentMethod method;
  final String reason;
  final String staff;
  final DateTime at;

  @override
  List<Object?> get props => [units, cents, method, reason, staff, at];
}

class Sale extends Entity {
  const Sale({
    required this.id,
    required this.number,
    required this.ticket,
    required this.payments,
    required this.date,
    this.staff = '',
    this.shiftId = '',
    this.refunds = const [],
  });

  @override
  final String id;
  final int number;
  final Ticket ticket;
  final List<Payment> payments;
  final DateTime date;
  final String staff;
  final String shiftId;
  final List<Refund> refunds;

  int get tipCents => payments.fold(0, (sum, p) => sum + p.tipCents);
  int get changeCents => payments.fold(0, (sum, p) => sum + p.changeCents);
  int get refundedCents => refunds.fold(0, (sum, r) => sum + r.cents);

  /// Kept revenue including tax, without tips.
  int get netCents => ticket.totalCents - refundedCents;
  bool get isRefunded => refundedCents > 0 && netCents == 0;

  int refundedUnits(String key) =>
      refunds.fold(0, (sum, r) => sum + (r.units[key] ?? 0));

  int refundableUnits(TicketLine line) =>
      line.quantity - refundedUnits(line.key);

  /// Money to return for [units] per line key. Discounts, rewards and tax are
  /// shared by value; rounding never adds up to more than was paid.
  int refundAmount(Map<String, int> units) {
    final subtotal = ticket.subtotalCents;
    if (subtotal == 0) return 0;
    var before = 0;
    var after = 0;
    for (final line in ticket.lines) {
      final done = refundedUnits(line.key);
      final extra = units[line.key] ?? 0;
      if (extra < 0 || done + extra > line.quantity) {
        throw ArgumentError.value(extra, line.name);
      }
      before += done * line.unitCents;
      after += (done + extra) * line.unitCents;
    }
    int share(int value) => (ticket.totalCents * value / subtotal).round();
    return share(after) - share(before);
  }

  Sale withRefund(Refund refund) => Sale(
    id: id,
    number: number,
    ticket: ticket,
    payments: payments,
    date: date,
    staff: staff,
    shiftId: shiftId,
    refunds: [...refunds, refund],
  );

  @override
  List<Object?> get props => [
    id,
    number,
    ticket,
    payments,
    date,
    staff,
    shiftId,
    refunds,
  ];
}

int nextSaleNumber(Iterable<Sale> sales) =>
    sales.fold<int>(1000, (max, s) => s.number > max ? s.number : max) + 1;
