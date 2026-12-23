import 'package:forkful/core/core.dart' show Equatable;

import 'cart.dart';

/// Everything the customer pays, in cents.
class Quote extends Equatable {
  const Quote({
    required this.subtotal,
    required this.delivery,
    required this.service,
    required this.discount,
    required this.tip,
  });

  /// The service fee is 5% of the food, at least 50c and at most \$4.
  factory Quote.of(Cart cart, {int tipPercent = 0, bool pickup = false}) {
    final subtotal = cart.subtotal;
    if (subtotal == 0) {
      return const Quote(
        subtotal: 0,
        delivery: 0,
        service: 0,
        discount: 0,
        tip: 0,
      );
    }
    final delivery = pickup || subtotal >= freeDeliveryFrom
        ? 0
        : cart.restaurant!.deliveryFee;
    final off = cart.voucher?.discount(subtotal, delivery) ?? 0;
    return Quote(
      subtotal: subtotal,
      delivery: delivery,
      service: (subtotal * 0.05).round().clamp(50, 400),
      discount: off.clamp(0, subtotal + delivery),
      tip: pickup ? 0 : (subtotal * tipPercent / 100).round(),
    );
  }

  static const freeDeliveryFrom = 4000;

  final int subtotal;
  final int delivery;
  final int service;
  final int discount;
  final int tip;

  int get total => subtotal + delivery + service - discount + tip;

  /// Cents left to spend for free delivery.
  int get toFreeDelivery =>
      delivery == 0 ? 0 : (freeDeliveryFrom - subtotal).clamp(0, 1 << 31);

  @override
  List<Object?> get props => [subtotal, delivery, service, discount, tip];
}
