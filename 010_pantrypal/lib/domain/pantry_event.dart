import 'package:pantrypal/core/core.dart' show Entity;

import 'pantry_item.dart';

enum EventKind {
  bought('Bought'),
  used('Used'),
  wasted('Thrown away'),
  opened('Opened'),
  corrected('Corrected');

  const EventKind(this.label);

  final String label;
}

const wasteReasons = [
  'Expired',
  'Went bad early',
  'Leftovers',
  'Did not like it',
];

/// Something that happened to the stock. Insights are built from these.
class PantryEvent extends Entity {
  const PantryEvent({
    required this.id,
    required this.kind,
    required this.itemId,
    required this.itemName,
    required this.group,
    required this.quantity,
    required this.unit,
    required this.value,
    required this.at,
    required this.by,
    this.reason = '',
  });

  @override
  final String id;
  final EventKind kind;
  final String itemId;
  final String itemName;
  final FoodGroup group;
  final int quantity;
  final String unit;

  /// Cents.
  final int value;
  final DateTime at;

  /// First name of the household member.
  final String by;

  /// Why food was thrown away.
  final String reason;

  @override
  List<Object?> get props => [
    id,
    kind,
    itemId,
    itemName,
    group,
    quantity,
    unit,
    value,
    at,
    by,
    reason,
  ];
}
