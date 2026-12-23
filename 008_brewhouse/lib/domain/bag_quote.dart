import 'package:brewhouse/core/core.dart' show Equatable;

import 'coffee_pass.dart';
import 'drink_config.dart';
import 'pickup_order.dart';

/// What a bag costs after the pass and a stamp reward, in cents.
class BagQuote extends Equatable {
  const BagQuote({
    required this.subtotal,
    required this.passDiscount,
    required this.rewardDiscount,
  });

  /// The pass covers one cup first; a reward then makes the most expensive
  /// remaining cup free, so both never apply to the same drink.
  factory BagQuote.of(
    List<BagLine> bag, {
    required bool useReward,
    required DateTime pickupAt,
    CoffeePass? pass,
    Iterable<PickupOrder> orders = const [],
  }) {
    final passDiscount = pass?.discountFor(bag, pickupAt, orders) ?? 0;
    final cups = [
      for (final line in bag)
        if (line.item.isDrink)
          for (var i = 0; i < line.quantity; i++) line,
    ]..sort((a, b) => b.unitPrice.compareTo(a.unitPrice));
    if (passDiscount > 0) {
      cups.removeAt(cups.indexWhere((l) => pass!.plan.covers(l.item)));
    }
    return BagQuote(
      subtotal: bag.subtotal,
      passDiscount: passDiscount,
      rewardDiscount: useReward && cups.isNotEmpty ? cups.first.unitPrice : 0,
    );
  }

  final int subtotal;
  final int passDiscount;
  final int rewardDiscount;

  int get total => subtotal - passDiscount - rewardDiscount;

  @override
  List<Object?> get props => [subtotal, passDiscount, rewardDiscount];
}
