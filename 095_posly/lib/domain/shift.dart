import 'package:posly/core/core.dart';

import 'sale.dart';

/// Cash added to or taken from the drawer outside of sales.
class CashMovement extends Equatable {
  const CashMovement({
    required this.cents,
    required this.reason,
    required this.staff,
    required this.at,
  });

  /// Negative when taken out.
  final int cents;
  final String reason;
  final String staff;
  final DateTime at;

  @override
  List<Object?> get props => [cents, reason, staff, at];
}

/// One cash drawer session from opening to counting.
class Shift extends Entity {
  const Shift({
    required this.id,
    required this.openedAt,
    required this.openedBy,
    required this.floatCents,
    this.movements = const [],
    this.closedAt,
    this.closedBy = '',
    this.countedCents,
    this.note = '',
  });

  @override
  final String id;
  final DateTime openedAt;
  final String openedBy;

  /// Cash in the drawer at the start.
  final int floatCents;
  final List<CashMovement> movements;
  final DateTime? closedAt;
  final String closedBy;
  final int? countedCents;
  final String note;

  bool get isOpen => closedAt == null;

  Shift addMovement(CashMovement movement) => Shift(
    id: id,
    openedAt: openedAt,
    openedBy: openedBy,
    floatCents: floatCents,
    movements: [...movements, movement],
  );

  Shift close({
    required int countedCents,
    required String by,
    required DateTime at,
    String note = '',
  }) => Shift(
    id: id,
    openedAt: openedAt,
    openedBy: openedBy,
    floatCents: floatCents,
    movements: movements,
    closedAt: at,
    closedBy: by,
    countedCents: countedCents,
    note: note,
  );

  @override
  List<Object?> get props => [
    id,
    openedAt,
    openedBy,
    floatCents,
    movements,
    closedAt,
    closedBy,
    countedCents,
    note,
  ];
}

/// Cash position of a shift. Refunds count in the shift that paid them out,
/// which may be later than the shift of the sale.
class DrawerSummary {
  DrawerSummary(this.shift, Iterable<Sale> all)
    : sales = all.where((s) => s.shiftId == shift.id).toList(),
      cashRefundCents = all
          .expand((s) => s.refunds)
          .where(
            (r) =>
                r.method == PaymentMethod.cash &&
                !r.at.isBefore(shift.openedAt) &&
                (shift.closedAt == null || !r.at.isAfter(shift.closedAt!)),
          )
          .fold(0, (sum, r) => sum + r.cents);

  final Shift shift;
  final List<Sale> sales;
  final int cashRefundCents;

  int get cashSalesCents => sales
      .expand((s) => s.payments)
      .where((p) => p.method == PaymentMethod.cash)
      .fold(0, (sum, p) => sum + p.cents);

  int get totalCents => sales.fold(0, (sum, s) => sum + s.ticket.totalCents);

  int get movementCents => shift.movements.fold(0, (sum, m) => sum + m.cents);

  int get expectedCents =>
      shift.floatCents + cashSalesCents - cashRefundCents + movementCents;

  /// Counted minus expected; negative means cash is missing.
  int? get varianceCents =>
      shift.countedCents == null ? null : shift.countedCents! - expectedCents;
}
