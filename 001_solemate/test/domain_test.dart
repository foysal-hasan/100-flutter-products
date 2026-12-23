import 'package:solemate/domain/address.dart';
import 'package:solemate/domain/bookmark.dart';
import 'package:solemate/domain/cart_line.dart';
import 'package:solemate/domain/cart_summary.dart';
import 'package:solemate/domain/drop.dart';
import 'package:solemate/domain/fit_profile.dart';
import 'package:solemate/domain/notice.dart';
import 'package:solemate/domain/order.dart';
import 'package:solemate/domain/review.dart';
import 'package:solemate/domain/shoe_size.dart';
import 'package:solemate/domain/size_alert.dart';
import 'package:solemate/domain/sneaker.dart';
import 'package:solemate/domain/sneaker_filter.dart';
import 'package:solemate/domain/store_policy.dart';

import 'support/test_app.dart';

final _now = DateTime(2026, 3, 10, 12);

CartLine _line(
  String id, {
  double price = 20,
  int quantity = 1,
  String? dropId,
  DateTime? reservedUntil,
}) => CartLine(
  id: id,
  productId: id,
  name: 'Item',
  size: 42,
  unitPrice: price,
  quantity: quantity,
  dropId: dropId,
  reservedUntil: reservedUntil,
);

Sneaker _shoe({
  double price = 90,
  Map<int, int> stock = const {41: 2, 42: 5},
  List<Restock> restocks = const [],
}) => Sneaker(
  id: 'x',
  name: 'Runner',
  brand: 'Halden',
  category: 'Running',
  colorway: 'Ember',
  price: price,
  colorValue: 0xFF000000,
  accentValue: 0xFFFFFFFF,
  stock: stock,
  restocks: restocks,
  description: '',
);

Order _order(
  List<CartLine> lines, {
  double discount = 0,
  double shipping = 9,
  DeliveryMethod method = DeliveryMethod.standard,
  DateTime? placedAt,
}) => Order(
  id: 'o',
  placedAt: placedAt ?? _now,
  lines: lines,
  subtotal: lines.fold(0, (sum, l) => sum + l.total),
  discount: discount,
  shipping: shipping,
  recipient: 'Ana',
  address: 'Here',
  method: method,
);

Drop _drop({int winRate = 50}) => Drop(
  id: 'd',
  sneakerId: 'x',
  kind: DropKind.draw,
  opensAt: _now,
  closesAt: _now.add(const Duration(hours: 10)),
  pairs: 10,
  story: '',
  winRate: winRate,
);

DropEntry _entry(int ticket) =>
    DropEntry(id: 'd', size: 42, enteredAt: _now, ticket: ticket);

void main() {
  group('cart', () {
    test('delivery is free from the threshold, but never for express', () {
      final lines = [_line('a', price: StorePolicy.freeShippingFrom)];
      expect(CartSummary.of([_line('a')]).shipping, 9);
      expect(CartSummary.of(lines).shipping, 0);
      expect(
        CartSummary.of(lines, method: DeliveryMethod.express).shipping,
        19,
      );
      expect(CartSummary.of(const []).total, 0);
    });

    test('promo is rounded to cents and skips drop pairs', () {
      final summary = CartSummary.of([
        _line('a', price: 33.33),
        _line('b', price: 200, dropId: 'd'),
      ], discountRate: promoRate(' sole15 ')!);
      expect(summary.discount, 5);
      expect(promoRate('NOPE'), isNull);
    });

    test('a discount below the threshold brings the fee back', () {
      expect(
        CartSummary.of([_line('a', price: 150)], discountRate: 0.1).shipping,
        9,
      );
    });

    test('lines report expiry, missing stock and removed products', () {
      final shoe = _shoe(stock: {42: 1});
      expect(lineProblem(_line('x'), shoe, _now), isNull);
      expect(lineProblem(_line('x', quantity: 2), shoe, _now), 'Only 1 left');
      expect(lineProblem(_line('x'), null, _now), 'No longer available');
      expect(
        lineProblem(_line('x', reservedUntil: _now), shoe, _now),
        'Reservation expired',
      );
    });

    test('drop pairs stay at one', () {
      expect(_line('x', dropId: 'd').copyWith(quantity: 4).quantity, 1);
      expect(_line('x').copyWith(quantity: 40).quantity, CartLine.maxQuantity);
    });
  });

  group('stock', () {
    final shoe = _shoe(restocks: [Restock(size: 43, at: _now, quantity: 3)]);

    test('restocks count from the moment they arrive', () {
      final before = _now.subtract(const Duration(seconds: 1));
      expect(shoe.availableAt(43, before), 0);
      expect(shoe.nextRestock(43, before)?.quantity, 3);
      expect(shoe.availableAt(43, _now), 3);
      expect(shoe.nextRestock(43, _now), isNull);
    });

    test('sales reduce restocked sizes and never go negative', () {
      expect(shoe.withStockChange(43, -2).availableAt(43, _now), 1);
      expect(shoe.withStockChange(43, -9).availableAt(43, _now), 0);
    });

    test('alerts fire when the size is available', () {
      final alert = SizeAlert(sneakerId: 'x', size: 43, createdAt: _now);
      expect(alert.isReady(shoe, _now), isTrue);
      expect(
        alert.isReady(shoe, _now.subtract(const Duration(hours: 1))),
        isFalse,
      );
      expect(alert.restockedAt(shoe, _now), _now);
    });
  });

  test('filter combines words, brand, size in stock and price', () {
    final shoe = _shoe();
    bool matches(SneakerFilter f) => f.matches(shoe, _now);
    expect(matches(const SneakerFilter(query: 'halden run')), isTrue);
    expect(matches(const SneakerFilter(query: 'halden court')), isFalse);
    expect(matches(const SneakerFilter(size: 42)), isTrue);
    expect(matches(const SneakerFilter(size: 45)), isFalse);
    expect(matches(const SneakerFilter(maxPrice: 80)), isFalse);
    expect(matches(const SneakerFilter(brands: {'Rimline'})), isFalse);
    expect(matches(const SneakerFilter(onlyReduced: true)), isFalse);
  });

  group('fit', () {
    test('converts foot length and adjusts for the model', () {
      const profile = FitProfile(footLengthCm: 26.5);
      expect(profile.baseSize, 42);
      expect(profile.sizeFor(ShoeFit.small), 43);
      expect(profile.sizeFor(ShoeFit.large), 41);
    });

    test('stays within the sizes the shop carries', () {
      expect(const FitProfile(footLengthCm: 31).sizeFor(ShoeFit.small), 45);
      expect(const FitProfile(footLengthCm: 22).sizeFor(ShoeFit.large), 39);
    });

    test('size systems', () {
      expect(SizeSystem.us.format(42), 'US 9');
      expect(SizeSystem.uk.format(42), 'UK 8');
    });
  });

  group('drops', () {
    test('phases switch exactly at the boundaries', () {
      final drop = _drop();
      expect(
        drop.phaseAt(_now.subtract(const Duration(seconds: 1))),
        DropPhase.upcoming,
      );
      expect(drop.phaseAt(_now), DropPhase.open);
      expect(drop.phaseAt(drop.closesAt), DropPhase.closed);
    });

    test('entry waits for the draw, then wins, loses or expires', () {
      final drop = _drop();
      expect(_entry(10).statusAt(drop, drop.closesAt), EntryStatus.pending);
      expect(_entry(49).statusAt(drop, drop.resultsAt), EntryStatus.won);
      expect(_entry(50).statusAt(drop, drop.resultsAt), EntryStatus.missed);
      final late = _entry(10).buyBefore(drop);
      expect(_entry(10).statusAt(drop, late), EntryStatus.expired);
      expect(
        _entry(10).copyWith(isPurchased: true).statusAt(drop, late),
        EntryStatus.purchased,
      );
    });

    test('entries are locked once the draw closes', () {
      final drop = _drop();
      expect(_entry(1).canEdit(drop, _now), isTrue);
      expect(_entry(1).canEdit(drop, drop.closesAt), isFalse);
    });
  });

  group('orders', () {
    test('stages follow elapsed time and express halves it', () {
      final order = _order([_line('a')]);
      final express = _order([_line('a')], method: DeliveryMethod.express);
      final later = _now.add(const Duration(hours: 36));
      expect(order.stageAt(_now), OrderStage.placed);
      expect(order.stageAt(later), OrderStage.shipped);
      expect(express.stageAt(later), OrderStage.delivered);
    });

    test('cancelling stops at packing', () {
      final order = _order([_line('a')]);
      expect(order.canCancel(_now.add(const Duration(hours: 5))), isTrue);
      expect(order.canCancel(_now.add(const Duration(hours: 6))), isFalse);
      expect(order.cancelled(_now).canCancel(_now), isFalse);
    });

    test('returns run for 30 days after delivery', () {
      final order = _order([_line('a')]);
      expect(order.canReturn(_now), isFalse);
      expect(order.canReturn(order.reachedAt(OrderStage.delivered)), isTrue);
      expect(order.canReturn(order.returnBefore), isFalse);
    });

    test('partial refunds share the discount, full ones include delivery', () {
      final order = _order([
        _line('a', price: 100),
        _line('b', price: 50),
      ], discount: 22.5);
      expect(order.refundFor(['a']), 85);
      expect(order.refundFor(['b']), 42.5);
      expect(order.refundFor(['a', 'b']), 136.5);
      expect(order.refundFor([]), 0);
    });
  });

  test('review summary reports average, spread and majority fit', () {
    Review review(int rating, ShoeFit fit) => Review(
      id: '$rating${fit.name}',
      sneakerId: 'x',
      authorId: 'a',
      author: 'A',
      rating: rating,
      body: '',
      fit: fit,
      size: 42,
      createdAt: _now,
    );
    final summary = ReviewSummary.of([
      review(5, ShoeFit.small),
      review(4, ShoeFit.small),
      review(4, ShoeFit.large),
    ]);
    expect(summary.average, 4.3);
    expect(summary.byStars[4], 2);
    expect(summary.fit, ShoeFit.small);
    expect(ReviewSummary.of(const []).average, 0);
  });

  test('only delivered pairs can be reviewed', () {
    final order = _order([_line('x')]);
    expect(ownedSize([order], 'x', _now), isNull);
    expect(ownedSize([order], 'x', _now.add(const Duration(days: 4))), 42);
  });

  test('inbox derives, orders and mutes notices', () {
    List<Notice> inbox({Set<NoticeKind> muted = const {}}) => buildInbox(
      now: _now.add(const Duration(hours: 12)),
      sneakers: [_shoe(price: 80)],
      drops: [_drop()],
      entries: [_entry(1)],
      reminders: const [DropReminder('d')],
      alerts: const [],
      saved: const [SavedItem('x', priceWhenSaved: 100)],
      orders: [
        _order([_line('a')]),
      ],
      muted: muted,
    );
    final all = inbox();
    expect(all.map((n) => n.id), containsAll(['won-d', 'open-d']));
    expect(all.where((n) => n.kind == NoticeKind.price), hasLength(1));
    for (var i = 1; i < all.length; i++) {
      expect(all[i - 1].at.isBefore(all[i].at), isFalse);
    }
    expect(
      inbox(muted: {NoticeKind.drop}).any((n) => n.kind == NoticeKind.drop),
      isFalse,
    );
  });

  test('postcodes', () {
    expect(validatePostcode('NW3 8QT'), isNull);
    expect(validatePostcode('10115'), isNull);
    expect(validatePostcode('ABC'), isNotNull);
    expect(validatePostcode(''), isNotNull);
  });
}
