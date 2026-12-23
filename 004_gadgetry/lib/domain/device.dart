import 'package:gadgetry/core/core.dart';

import 'cart.dart';
import 'gadget.dart';
import 'order.dart';

/// Something the customer owns, bought here or registered by hand.
class Device extends Entity {
  const Device({
    required this.id,
    required this.name,
    required this.kind,
    required this.serial,
    required this.purchasedAt,
    required this.price,
    this.gadgetId,
    this.orderId,
    this.hasShield = false,
  });

  static const warrantyMonths = 24;
  static const shieldMonths = 36;

  @override
  final String id;
  final String name;
  final GadgetKind kind;
  final String serial;
  final DateTime purchasedAt;
  final double price;
  final String? gadgetId;

  /// Null for devices registered by hand.
  final String? orderId;
  final bool hasShield;

  DateTime get coveredUntil =>
      addMonths(purchasedAt, hasShield ? shieldMonths : warrantyMonths);

  bool isCoveredAt(DateTime now) => now.isBefore(coveredUntil);

  /// Share of the cover that is left, from 0 to 1.
  double coverLeft(DateTime now) {
    final total = coveredUntil.difference(purchasedAt).inDays;
    return (coveredUntil.difference(now).inDays / total).clamp(0, 1);
  }

  @override
  List<Object?> get props => [
    id,
    name,
    kind,
    serial,
    purchasedAt,
    price,
    gadgetId,
    orderId,
    hasShield,
  ];
}

/// Delivered devices from [orders] followed by [registered] ones, newest
/// first. Accessories and returned items are left out.
List<Device> devicesOf(
  List<Order> orders,
  List<Device> registered,
  List<Gadget> gadgets,
  DateTime now,
) {
  final byId = {for (final gadget in gadgets) gadget.id: gadget};
  return [
    for (final order in orders)
      if (order.isDeliveredAt(now))
        for (final line in order.lines)
          if (byId[line.gadgetId] case final gadget?)
            if (!gadget.isAccessory && !order.returnedLineIds.contains(line.id))
              for (var i = 0; i < line.quantity; i++)
                Device(
                  id: '${order.id}/${line.id}/$i',
                  name: line.name,
                  kind: gadget.kind,
                  serial: serialFor('${order.id}/${line.id}/$i'),
                  purchasedAt: order.deliveredAt,
                  price: line.unitPrice,
                  gadgetId: gadget.id,
                  orderId: order.id,
                  hasShield: line.hasShield,
                ),
    ...registered,
  ]..sort((a, b) => b.purchasedAt.compareTo(a.purchasedAt));
}

/// Stable ten-character serial number for a sold unit.
String serialFor(String unitId) {
  final hash = unitId.codeUnits.fold<int>(
    7,
    (hash, unit) => (hash * 33 + unit) % 0x7fffffff,
  );
  return 'GX${hash.toRadixString(36).toUpperCase().padLeft(8, '0')}';
}

/// Letters and digits, 8 to 16 characters.
String? validateSerial(String? value) =>
    RegExp(r'^[A-Za-z0-9]{8,16}$').hasMatch(value?.trim() ?? '')
    ? null
    : 'Use 8 to 16 letters and digits';
