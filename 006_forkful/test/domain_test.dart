import 'package:flutter_test/flutter_test.dart';
import 'package:forkful/domain/activity.dart';
import 'package:forkful/domain/address.dart';
import 'package:forkful/domain/cart.dart';
import 'package:forkful/domain/checkout.dart';
import 'package:forkful/domain/delivery_slots.dart';
import 'package:forkful/domain/food_order.dart';
import 'package:forkful/domain/insights.dart';
import 'package:forkful/domain/payment_card.dart';
import 'package:forkful/domain/quote.dart';
import 'package:forkful/domain/restaurant.dart';
import 'package:forkful/domain/restaurant_filter.dart';
import 'package:forkful/domain/rewards.dart';
import 'package:forkful/domain/voucher.dart';

const _small = DishOption(id: 's', name: 'Small');
const _large = DishOption(id: 'l', name: 'Large', price: 300);
const _size = OptionGroup(
  id: 'size',
  name: 'Size',
  min: 1,
  options: [_small, _large],
);
const _cheese = DishOption(id: 'c', name: 'Cheese', price: 150);
const _extras = OptionGroup(
  id: 'extras',
  name: 'Extras',
  options: [
    _cheese,
    DishOption(id: 'o', name: 'Olives', price: 100),
  ],
  max: 1,
);

const _dish = Dish(
  id: 'd',
  name: 'Margherita',
  description: '',
  price: 1000,
  section: 'Pizza',
  groups: [_size, _extras],
  diets: [Diet.vegetarian],
);

Restaurant _place({
  String id = 'r',
  int opensAt = 12 * 60,
  int closesAt = 22 * 60,
  List<Dish> menu = const [_dish],
  double rating = 4.5,
}) => Restaurant(
  id: id,
  name: 'Place $id',
  cuisine: 'Pizza',
  about: '',
  street: '1 Street',
  rating: rating,
  ratingCount: 10,
  minutes: 30,
  distanceKm: 1,
  priceTier: 2,
  deliveryFee: 300,
  minOrder: 1200,
  opensAt: opensAt,
  closesAt: closesAt,
  color: 0,
  favourite: false,
  menu: menu,
);

const _line = CartLine(dish: _dish, options: [_large]);
final _now = DateTime(2026, 12, 16, 18, 40);

Voucher _voucher({
  VoucherKind kind = VoucherKind.fixed,
  int value = 500,
  int? cap,
  int minSpend = 0,
  String? cuisine,
}) => Voucher(
  id: 'v',
  code: 'V',
  title: '',
  kind: kind,
  value: value,
  cap: cap,
  minSpend: minSpend,
  cuisine: cuisine,
  expiresAt: DateTime(2026, 12, 20),
);

FoodOrder _order({
  DateTime? placedAt,
  DateTime? scheduledFor,
  int discount = 0,
  List<OrderItem> items = const [
    OrderItem(dishId: 'd', name: 'A', quantity: 1, total: 1000),
    OrderItem(dishId: 'e', name: 'B', quantity: 2, total: 3000),
  ],
}) => FoodOrder(
  id: 'o',
  number: 'FK2001',
  restaurantId: 'r',
  restaurantName: 'Place',
  cuisine: 'Pizza',
  color: 0,
  items: items,
  subtotal: 4000,
  delivery: 0,
  service: 200,
  discount: discount,
  tip: 0,
  address: '',
  payment: 'Cash',
  placedAt: placedAt ?? _now,
  minutes: 24,
  scheduledFor: scheduledFor,
);

void main() {
  group('cart', () {
    test('merges equal lines and keeps different options apart', () {
      final cart = const Cart()
          .add(_place(), _line)
          .add(_place(), _line)
          .add(_place(), const CartLine(dish: _dish, options: [_small]));
      expect(cart.lines, hasLength(2));
      expect(cart.subtotal, 3600);
      expect(cart.setQuantity(cart.lines.first.key, 0).lines, hasLength(1));
    });

    test('starts over for another restaurant', () {
      final cart = const Cart()
          .add(_place(), _line)
          .add(_place(id: 'x'), _line);
      expect(cart.restaurant!.id, 'x');
      expect(cart.count, 1);
    });

    test('editing a line into an existing one merges them', () {
      const small = CartLine(dish: _dish, options: [_small]);
      final cart = const Cart().add(_place(), _line).add(_place(), small);
      final edited = cart.replace(small.key, _line);
      expect(edited.lines.single.quantity, 2);
    });

    test('required single choice switches and cannot be cleared', () {
      const line = CartLine(dish: _dish);
      expect(line.missingGroup, _size);
      final large = line.toggle(_size, _large);
      expect(large.missingGroup, isNull);
      expect(large.toggle(_size, _large), large);
      expect(large.toggle(_size, _small).options, [_small]);
    });

    test('reorder uses current prices and reports missing dishes', () {
      final order = _order(
        items: const [
          OrderItem(
            dishId: 'd',
            name: 'Margherita',
            quantity: 2,
            total: 1,
            optionIds: ['l'],
          ),
          OrderItem(dishId: 'gone', name: 'Old', quantity: 1, total: 1),
        ],
      );
      final (cart, missing) = Cart.reorder(_place(), order);
      expect(cart.subtotal, 2600);
      expect(missing, ['Old']);
    });
  });

  group('quote', () {
    final cart = const Cart().add(_place(), _line.copyWith(quantity: 2));

    test('adds delivery, bounded service fee and tip', () {
      final quote = Quote.of(cart, tipPercent: 10);
      expect(quote.delivery, 300);
      expect(quote.service, 130);
      expect(quote.tip, 260);
      expect(quote.total, 2600 + 300 + 130 + 260);
      expect(quote.toFreeDelivery, 1400);
    });

    test('delivery is free from the threshold and for pickup', () {
      final big = cart.setQuantity(_line.key, 4);
      expect(Quote.of(big).delivery, 0);
      final pickup = Quote.of(cart, tipPercent: 20, pickup: true);
      expect((pickup.delivery, pickup.tip), (0, 0));
    });

    test('percentage vouchers respect their cap', () {
      final v = _voucher(kind: VoucherKind.percent, value: 50, cap: 800);
      expect(Quote.of(cart.withVoucher(v)).discount, 800);
      final ride = _voucher(kind: VoucherKind.freeDelivery);
      expect(Quote.of(cart.withVoucher(ride)).discount, 300);
    });
  });

  test('voucher explains why it cannot be used', () {
    final cart = const Cart().add(_place(), _line);
    expect(_voucher().problemFor(cart, _now), isNull);
    expect(
      _voucher(minSpend: 2000).problemFor(cart, _now),
      r'Add $7.00 more to use',
    );
    expect(
      _voucher(cuisine: 'Indian').problemFor(cart, _now),
      'Only for Indian',
    );
    expect(_voucher().problemFor(cart, DateTime(2026, 12, 20)), 'Expired');
    expect(_voucher().markUsed(_now).problemFor(cart, _now), 'Already used');
  });

  group('opening hours', () {
    final late = _place(opensAt: 17 * 60, closesAt: 2 * 60);

    test('span midnight', () {
      expect(late.isOpenAt(DateTime(2026, 1, 1, 1, 59)), isTrue);
      expect(late.isOpenAt(DateTime(2026, 1, 1, 2)), isFalse);
      expect(late.isOpenAt(DateTime(2026, 1, 1, 17)), isTrue);
    });

    test('next opening rolls to tomorrow after closing', () {
      expect(
        _place().nextOpening(DateTime(2026, 12, 31, 23)),
        DateTime(2027, 1, 1, 12),
      );
    });

    test('slots leave time to cook and stay within hours', () {
      final slots = deliverySlots(_place(), _now);
      expect(slots.first, DateTime(2026, 12, 16, 19, 30));
      expect(slots, isNot(contains(DateTime(2026, 12, 16, 22))));
      expect(slots, isNot(contains(DateTime(2026, 12, 17, 12))));
      expect(slots, contains(DateTime(2026, 12, 17, 12, 30)));
    });
  });

  test('checkout names the first problem', () {
    final cart = const Cart().add(_place(), _line);
    const address = Address(
      id: 'a',
      kind: AddressKind.home,
      label: 'Home',
      street: '1 Road',
      details: '',
      instructions: '',
      isDefault: true,
    );
    CheckoutDraft draft({Address? to = address, bool cash = true}) =>
        CheckoutDraft(cart: cart, address: to, payWithCash: cash);
    expect(draft().problemAt(_now), isNull);
    expect(draft(to: null).problemAt(_now), 'Add a delivery address');
    expect(draft(cash: false).problemAt(_now), 'Add a payment method');
    expect(
      draft().problemAt(DateTime(2026, 12, 16, 23)),
      startsWith('Closed now'),
    );
    expect(CheckoutDraft.nextNumber([_order()]), 'FK2002');
  });

  group('order', () {
    DateTime at(int seconds) => _now.add(Duration(seconds: seconds));

    test('moves through stages and closes the cancellation window', () {
      final order = _order();
      expect(order.stageAt(at(0)), OrderStage.confirmed);
      expect(order.canCancelAt(at(17)), isTrue);
      expect(order.stageAt(at(18)), OrderStage.preparing);
      expect(order.canCancelAt(at(18)), isFalse);
      expect(order.stageAt(at(60)), OrderStage.onTheWay);
      expect(order.stageAt(at(120)), OrderStage.delivered);
      expect(order.riderProgressAt(at(90)), 0.5);
    });

    test('scheduled orders arrive at their slot', () {
      final slot = DateTime(2026, 12, 16, 20);
      final order = _order(scheduledFor: slot);
      expect(order.stageAt(_now), OrderStage.scheduled);
      expect(order.stageAt(slot), OrderStage.delivered);
    });

    test('refund removes the discount share and respects the window', () {
      final order = _order(discount: 400);
      expect(order.refundFor([order.items.first]), 900);
      expect(order.refundFor(order.items), 3600);
      final delivered = order.deliveredAt;
      expect(order.canReportAt(delivered.add(const Duration(days: 7))), isTrue);
      expect(
        order.canReportAt(delivered.add(const Duration(days: 7, seconds: 1))),
        isFalse,
      );
    });
  });

  test('card rules check number, expiry and network', () {
    expect(CardRules.number('4242 4242 4242 4242'), isNull);
    expect(CardRules.number('4242 4242 4242 4241'), 'Check the card number');
    expect(CardRules.networkOf('5555'), 'Mastercard');
    expect(CardRules.expiry('12/26', DateTime(2026, 12, 31)), isNull);
    expect(CardRules.expiry('12/26', DateTime(2027)), 'Card expired');
    expect(CardRules.expiry('13/27', _now), 'Use MM/YY');
  });

  test('rewards count delivered food and subtract redemptions', () {
    final old = _order(placedAt: DateTime(2026, 12), discount: 550);
    final active = _order();
    final spent = Rewards.redeem(RewardTier.all.first, id: 'v', now: _now);
    final rewards = Rewards.from([old, old, old, active], [spent], _now);
    expect(rewards.earned, 34 * 3);
    expect(rewards.balance, 34 * 3 - 80);
    expect(rewards.canRedeem(RewardTier.all.first), isFalse);
  });

  test('insights group by calendar month and skip cancelled orders', () {
    final december = _order(placedAt: DateTime(2026, 12));
    final november = _order(placedAt: DateTime(2026, 11, 30, 20));
    final insights = SpendInsights.from([
      december,
      november,
      december.copyWith(cancelledAt: _now),
    ], _now);
    expect(insights.thisMonth, 4200);
    expect(insights.lastMonth, 4200);
    expect(insights.orderCount, 2);
    expect(insights.average, 4200);
  });

  test('filter ranks open kitchens first and searches dishes', () {
    final closed = _place(id: 'a', closesAt: 13 * 60, rating: 5);
    final open = _place(id: 'b', rating: 4);
    const filter = RestaurantFilter(query: 'marg', sort: RestaurantSort.rating);
    expect(filter.apply([closed, open], _now), [open, closed]);
    expect(filter.copyWith(openNow: true).apply([closed, open], _now), [open]);
    expect(filter.copyWith(diet: () => Diet.vegan).matches(open, _now), false);
  });

  test('activity asks for a rating and warns about expiring offers', () {
    final order = _order(placedAt: DateTime(2026, 12, 15));
    List<Activity> build() => buildActivity(
      orders: [order],
      vouchers: [_voucher()],
      reviews: const [],
      now: _now,
    );
    expect(build().map((a) => a.kind), [
      ActivityKind.rate,
      ActivityKind.voucher,
    ]);
    expect(build().last.isUnread(const {}, _now), isTrue);
    expect(build().last.isUnread(const {'voucher-v'}, _now), isFalse);
    final nextMonth = _now.add(const Duration(days: 30));
    expect(build().last.isUnread(const {}, nextMonth), isFalse);
  });
}
