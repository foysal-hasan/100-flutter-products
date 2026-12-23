import 'package:forkful/core/core.dart' show Equatable;

import 'address.dart';
import 'cart.dart';
import 'delivery_slots.dart';
import 'food_order.dart';
import 'payment_card.dart';
import 'quote.dart';

/// Everything chosen on the way to placing an order.
class CheckoutDraft extends Equatable {
  const CheckoutDraft({
    required this.cart,
    this.address,
    this.card,
    this.payWithCash = false,
    this.pickup = false,
    this.scheduledFor,
    this.tipPercent = 0,
    this.contactless = false,
    this.cutlery = false,
  });

  final Cart cart;
  final Address? address;
  final PaymentCard? card;
  final bool payWithCash;
  final bool pickup;
  final DateTime? scheduledFor;
  final int tipPercent;
  final bool contactless;
  final bool cutlery;

  Quote get quote => Quote.of(cart, tipPercent: tipPercent, pickup: pickup);

  /// Collecting skips the ride.
  int get minutes {
    final base = cart.restaurant?.minutes ?? 0;
    return pickup ? (base * 0.6).round().clamp(10, 60) : base;
  }

  /// What still blocks the order, or null when it can be placed.
  String? problemAt(DateTime now) {
    final restaurant = cart.restaurant;
    if (restaurant == null || cart.isEmpty) return 'Your cart is empty';
    if (cart.shortfall > 0) return 'Below the restaurant minimum';
    if (!pickup && address == null) return 'Add a delivery address';
    if (scheduledFor == null && !restaurant.isOpenAt(now)) {
      return 'Closed now. Schedule your order instead';
    }
    if (scheduledFor != null &&
        !deliverySlots(restaurant, now).contains(scheduledFor)) {
      return 'That time is no longer available';
    }
    if (!payWithCash) {
      if (card == null) return 'Add a payment method';
      if (card!.isExpiredAt(now)) return 'This card has expired';
    }
    return cart.voucher?.problemFor(cart, now);
  }

  FoodOrder toOrder({
    required String id,
    required String number,
    required DateTime now,
  }) {
    final restaurant = cart.restaurant!;
    final price = quote;
    return FoodOrder(
      id: id,
      number: number,
      restaurantId: restaurant.id,
      restaurantName: restaurant.name,
      cuisine: restaurant.cuisine,
      color: restaurant.color,
      items: [
        for (final line in cart.lines)
          OrderItem(
            dishId: line.dish.id,
            name: line.dish.name,
            art: line.dish.art,
            quantity: line.quantity,
            total: line.total,
            optionIds: [for (final o in line.options) o.id],
            optionNames: [for (final o in line.options) o.name],
            note: line.note.trim(),
          ),
      ],
      subtotal: price.subtotal,
      delivery: price.delivery,
      service: price.service,
      discount: price.discount,
      tip: price.tip,
      address: pickup ? restaurant.street : address!.oneLine,
      instructions: [
        if (contactless && !pickup) 'Leave at the door',
        if (cutlery) 'Include cutlery',
        if (!pickup && address!.instructions.isNotEmpty) address!.instructions,
      ].join('. '),
      payment: payWithCash ? 'Cash' : card!.label,
      pickup: pickup,
      voucherId: cart.voucher?.id,
      placedAt: now,
      minutes: minutes,
      scheduledFor: scheduledFor,
    );
  }

  static String nextNumber(Iterable<FoodOrder> orders) {
    final highest = orders.fold(2000, (max, o) {
      final n = int.tryParse(o.number.replaceFirst('FK', '')) ?? 0;
      return n > max ? n : max;
    });
    return 'FK${highest + 1}';
  }

  @override
  List<Object?> get props => [
    cart,
    address,
    card,
    payWithCash,
    pickup,
    scheduledFor,
    tipPercent,
    contactless,
    cutlery,
  ];
}
