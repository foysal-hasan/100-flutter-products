import 'package:stockroom/core/core.dart';

import 'product.dart';

enum MovementType {
  stockIn('Stock in', Icons.south_west_rounded),
  stockOut('Stock out', Icons.north_east_rounded),
  transfer('Transfer', Icons.swap_horiz_rounded),
  adjustment('Count correction', Icons.fact_check_outlined);

  const MovementType(this.label, this.icon);

  final String label;
  final IconData icon;

  /// Reasons a person can choose from.
  List<String> get reasons => switch (this) {
    stockIn => const ['Delivery', 'Customer return', 'Found'],
    stockOut => const ['Sale', 'Used on job', 'Damaged', 'Lost'],
    transfer => const ['Restock', 'Job site', 'Return to store'],
    adjustment => const ['Count'],
  };
}

/// One line of the stock ledger. Movements are never edited; a mistake is
/// corrected with a [reversal].
class Movement extends Entity {
  const Movement({
    required this.id,
    required this.productId,
    required this.productName,
    required this.type,
    required this.quantity,
    required this.reason,
    required this.date,
    required this.locationId,
    this.toLocationId,
    this.actor = '',
    this.reference = '',
    this.reverses,
  });

  @override
  final String id;
  final String productId;
  final String productName;
  final MovementType type;

  /// Units moved. Negative only for corrections that reduce stock.
  final int quantity;
  final String reason;
  final DateTime date;
  final String locationId;

  /// Destination of a transfer.
  final String? toLocationId;
  final String actor;

  /// Purchase order or count number.
  final String reference;

  /// Id of the movement this one cancels out.
  final String? reverses;

  /// Effect on total stock across all locations.
  int get signedQuantity => switch (type) {
    MovementType.stockIn || MovementType.adjustment => quantity,
    MovementType.stockOut => -quantity,
    MovementType.transfer => 0,
  };

  /// [product] after this movement, or null when it is impossible: stock would
  /// go negative or a transfer has no other destination.
  Product? applyTo(Product product) {
    final from = product.at(locationId);
    switch (type) {
      case MovementType.stockIn ||
          MovementType.stockOut ||
          MovementType.adjustment:
        final next = from + signedQuantity;
        if (next < 0) return null;
        return product.copyWith(stock: {...product.stock, locationId: next});
      case MovementType.transfer:
        final target = toLocationId;
        if (target == null || target == locationId || from < quantity) {
          return null;
        }
        return product.copyWith(
          stock: {
            ...product.stock,
            locationId: from - quantity,
            target: product.at(target) + quantity,
          },
        );
    }
  }

  Movement reversal({
    required String id,
    required String actor,
    required DateTime now,
  }) => Movement(
    id: id,
    productId: productId,
    productName: productName,
    type: switch (type) {
      MovementType.stockIn => MovementType.stockOut,
      MovementType.stockOut => MovementType.stockIn,
      _ => type,
    },
    quantity: type == MovementType.adjustment ? -quantity : quantity,
    reason: 'Reversal',
    date: now,
    locationId: type == MovementType.transfer ? toLocationId! : locationId,
    toLocationId: type == MovementType.transfer ? locationId : null,
    actor: actor,
    reference: reference,
    reverses: this.id,
  );

  @override
  List<Object?> get props => [
    id,
    productId,
    productName,
    type,
    quantity,
    reason,
    date,
    locationId,
    toLocationId,
    actor,
    reference,
    reverses,
  ];
}

/// Units on hand at the end of each of the last [days] days, oldest first,
/// found by walking the ledger back from today's stock.
List<int> stockHistory(
  Product product,
  Iterable<Movement> movements,
  DateTime now, {
  int days = 30,
}) {
  final own = movements.where((m) => m.productId == product.id).toList();
  return [
    for (var back = days - 1; back >= 0; back--)
      () {
        final nextDay = DateTime(now.year, now.month, now.day - back + 1);
        final later = own.where((m) => !m.date.isBefore(nextDay));
        final level =
            product.quantity -
            later.fold<int>(0, (s, m) => s + m.signedQuantity);
        return level < 0 ? 0 : level;
      }(),
  ];
}
