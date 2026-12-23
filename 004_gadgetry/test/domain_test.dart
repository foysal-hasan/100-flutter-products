import 'package:gadgetry/domain/cart.dart';
import 'package:gadgetry/domain/claim.dart';
import 'package:gadgetry/domain/device.dart';
import 'package:gadgetry/domain/gadget.dart';
import 'package:gadgetry/domain/matching.dart';
import 'package:gadgetry/domain/notice.dart';
import 'package:gadgetry/domain/order.dart';
import 'package:gadgetry/domain/trade_in.dart';

import 'support/test_app.dart';

final _now = DateTime(2026, 3, 10, 12);

Gadget _gadget(
  String id, {
  Map<int, double> prices = const {90: 100},
  double? hours,
  double? weight,
  int stock = 5,
  String category = 'Laptops',
}) => Gadget(
  id: id,
  name: 'Laptop $id',
  category: category,
  kind: GadgetKind.laptop,
  color: 0xFF000000,
  summary: '',
  specs: [
    if (hours != null)
      Spec(
        label: 'Battery',
        value: '$hours hours',
        amount: hours,
        trait: Trait.battery,
      ),
    if (weight != null)
      Spec(
        label: 'Weight',
        value: '$weight kg',
        amount: weight,
        trait: Trait.portability,
        isLowerBetter: true,
      ),
  ],
  prices: [
    for (final MapEntry(key: age, value: price) in prices.entries)
      PricePoint(_now.subtract(Duration(days: age)), price),
  ],
  stock: stock,
);

CartLine _line(
  String id, {
  double price = 100,
  int quantity = 1,
  bool shield = false,
}) => CartLine(
  id: id,
  gadgetId: id,
  name: id,
  variant: '',
  unitPrice: price,
  quantity: quantity,
  hasShield: shield,
);

Order _order({
  List<CartLine>? lines,
  double discount = 0,
  int daysAgo = 0,
  Map<String, double> matches = const {},
}) => Order(
  id: 'o',
  placedAt: _now.subtract(Duration(days: daysAgo)),
  lines: lines ?? [_line('a')],
  discount: discount,
  shipping: 0,
  credit: 0,
  recipient: 'Ana',
  address: 'Here',
  priceMatches: matches,
);

Device _device({int monthsAgo = 1, bool shield = false, double price = 400}) =>
    Device(
      id: 'd',
      name: 'Phone',
      kind: GadgetKind.phone,
      serial: 'ABCDEFGH',
      purchasedAt: addMonths(_now, -monthsAgo),
      price: price,
      hasShield: shield,
    );

void main() {
  group('matching', () {
    final light = _gadget('a', hours: 10, weight: 1);
    final long = _gadget('b', hours: 20, weight: 2, prices: {90: 200});

    test('scales within the category and respects direction', () {
      final scores = traitScores(light, [light, long]);
      expect(scores[Trait.battery], 0);
      expect(scores[Trait.portability], 100);
      expect(scores[Trait.value], 100);
      expect(scores.containsKey(Trait.performance), isFalse);
    });

    test('priorities change the winner', () {
      int score(Gadget g, Trait trait) =>
          matchScore(g, [light, long], {trait})!;
      expect(
        score(long, Trait.battery),
        greaterThan(score(light, Trait.battery)),
      );
      expect(
        score(light, Trait.portability),
        greaterThan(score(long, Trait.portability)),
      );
      expect(matchScore(light, [light, long], const {}), isNull);
    });

    test('marks winners, ties and missing values', () {
      final rows = {
        for (final row in compareSpecs([light, long, _gadget('c', hours: 20)]))
          row.label: row,
      };
      expect(rows['Battery']!.winners, {1, 2});
      expect(rows['Weight']!.winners, {0});
      expect(rows['Weight']!.values.last, SpecRow.missing);
      expect(rows['Price']!.winners, {0, 2});
      final same = compareSpecs([light, light]);
      expect(same.every((r) => r.winners.isEmpty && r.isSame), isTrue);
    });

    test('comparison holds three, dropping the oldest', () {
      expect(toggleCompared(['a', 'b', 'c'], 'd'), ['b', 'c', 'd']);
      expect(toggleCompared(['a', 'b'], 'a'), ['b']);
    });

    test('browse filters words, category and price', () {
      final all = [light, long];
      expect(browse(all, query: 'laptop b'), [long]);
      expect(browse(all, category: 'Phones'), isEmpty);
      expect(browse(all, maxPrice: 150), [light]);
      expect(browse(all, sort: GadgetSort.priceHigh).first, long);
    });
  });

  group('prices', () {
    final gadget = _gadget('a', prices: {90: 100, 10: 80});

    test('history answers for any day', () {
      expect(gadget.price, 80);
      expect(gadget.priceOn(_now.subtract(const Duration(days: 11))), 100);
      expect(gadget.priceOn(_now.subtract(const Duration(days: 10))), 80);
      expect(gadget.priceOn(DateTime(2000)), 100);
    });

    test('alert fires at the target or below', () {
      PriceAlert alert(double target) =>
          PriceAlert(id: 'a', target: target, createdAt: _now);
      expect(alert(80).isReached(gadget), isTrue);
      expect(alert(79).isReached(gadget), isFalse);
    });

    test('price match pays the difference once, within 30 days', () {
      final line = _line('a', quantity: 2);
      final order = _order(lines: [line], daysAgo: 20);
      expect(order.priceMatchFor(line, gadget, _now), 40);
      expect(
        _order(lines: [line], daysAgo: 30).priceMatchFor(line, gadget, _now),
        isNull,
      );
      expect(
        _order(lines: [line], daysAgo: 5).priceMatchFor(line, gadget, _now),
        isNull,
        reason: 'bought at the lower price',
      );
      expect(
        order
            .copyWith(priceMatches: {'a': 40})
            .priceMatchFor(line, gadget, _now),
        isNull,
      );
    });

    test('price match accounts for the promo already received', () {
      final order = _order(discount: 5, daysAgo: 20);
      expect(order.priceMatchFor(order.lines.first, gadget, _now), 15);
    });
  });

  group('cart', () {
    test('promo skips the shield plan', () {
      final summary = CartSummary.of([
        _line('a', price: 200, shield: true),
      ], discountRate: 0.05);
      expect(summary.shields, 24);
      expect(summary.discount, 10);
      expect(summary.total, 226);
      expect(StorePolicy.shieldFee(50), 19);
    });

    test('trade-in never pays out more than the bill', () {
      final summary = CartSummary.of([_line('a', price: 50)], tradeIn: 255);
      expect(summary.credit, 62);
      expect(summary.total, 0);
    });

    test('configurations share the stock', () {
      final gadget = _gadget('a', stock: 2);
      final lines = [_line('a', quantity: 2), _line('a')];
      expect(lineProblem(lines.first, lines, gadget), 'Only 2 left');
      expect(lineProblem(_line('a'), [_line('a')], gadget), isNull);
    });
  });

  group('instalments', () {
    test('sum exactly, with odd cents first', () {
      final plan = instalments(100, 6, _now);
      expect(plan.first.amount, 16.7);
      expect(plan.last.amount, 16.66);
      final cents = plan.fold<int>(0, (s, p) => s + (p.amount * 100).round());
      expect(cents, 10000);
    });

    test('dates stay in short months', () {
      final plan = instalments(300, 3, DateTime(2026, 1, 31));
      expect(plan[1].dueOn, DateTime(2026, 2, 28));
      expect(plan[2].dueOn, DateTime(2026, 3, 31));
    });
  });

  group('trade-in', () {
    const model = TradeModel(
      id: 't',
      name: 'Phone',
      kind: GadgetKind.phone,
      topValue: 320,
    );

    test('value follows the answers', () {
      double value(DeviceCondition c, {bool on = true, bool crack = false}) =>
          tradeInValue(
            model,
            condition: c,
            powersOn: on,
            hasCrackedScreen: crack,
          );
      expect(value(DeviceCondition.flawless), 320);
      expect(value(DeviceCondition.good), 255);
      expect(value(DeviceCondition.good, crack: true), 150);
      expect(value(DeviceCondition.worn, on: false), 40);
    });

    test('offers expire after 14 days unless used', () {
      final offer = TradeIn(
        id: 'x',
        modelId: 't',
        name: 'Phone',
        kind: GadgetKind.phone,
        condition: DeviceCondition.good,
        value: 255,
        createdAt: _now,
      );
      expect(offer.statusAt(_now), TradeInStatus.ready);
      expect(offer.statusAt(offer.validUntil), TradeInStatus.expired);
      expect(
        offer.usedOn('o').statusAt(offer.validUntil),
        TradeInStatus.applied,
      );
    });
  });

  group('devices and repairs', () {
    test(
      'delivered gadgets become devices, accessories and returns do not',
      () {
        final gadgets = [
          _gadget('a'),
          _gadget('b', category: Gadget.accessories),
        ];
        final lines = [_line('a', quantity: 2), _line('b')];
        final order = _order(lines: lines, daysAgo: 5);
        expect(devicesOf([order], const [], gadgets, _now), hasLength(2));
        expect(
          devicesOf(
            [
              order.copyWith(returnedLineIds: ['a']),
            ],
            const [],
            gadgets,
            _now,
          ),
          isEmpty,
        );
        expect(devicesOf([_order()], const [], gadgets, _now), isEmpty);
      },
    );

    test('serial numbers are stable and valid', () {
      expect(serialFor('o/a/0'), serialFor('o/a/0'));
      expect(serialFor('o/a/0'), isNot(serialFor('o/a/1')));
      expect(validateSerial(serialFor('o/a/0')), isNull);
      expect(validateSerial('short'), isNotNull);
    });

    test('cover depends on age, plan and issue', () {
      double cost(Device device, Issue issue) =>
          coverageFor(device, issue, _now).cost;
      expect(cost(_device(), Issue.battery), 0);
      expect(cost(_device(), Issue.liquid), 100);
      expect(cost(_device(shield: true), Issue.liquid), 49);
      expect(cost(_device(monthsAgo: 25), Issue.battery), 100);
      expect(cost(_device(monthsAgo: 25, shield: true), Issue.battery), 0);
      expect(cost(_device(monthsAgo: 40, price: 60), Issue.battery), 39);
    });

    test('a repair can be withdrawn until it is diagnosed', () {
      final claim = Claim(
        id: 'c',
        deviceId: 'd',
        deviceName: 'Phone',
        issue: Issue.battery,
        description: '',
        handover: Handover.store,
        cost: 0,
        filedAt: _now,
      );
      expect(claim.canWithdraw(_now.add(const Duration(hours: 23))), isTrue);
      expect(claim.canWithdraw(_now.add(const Duration(days: 1))), isFalse);
      expect(claim.isOpenAt(_now.add(const Duration(days: 5))), isFalse);
      expect(claim.withdrawn(_now).isOpenAt(_now), isFalse);
    });
  });

  test('refund removes discount share and earlier price match', () {
    final order = _order(
      lines: [_line('a'), _line('b', price: 300)],
      discount: 20,
      daysAgo: 5,
      matches: {'a': 10},
    );
    expect(order.refundFor(order.lines.first), 85);
    expect(order.canReturn(order.lines.first, _now), isTrue);
    expect(order.canReturn(order.lines.first, order.returnBefore), isFalse);
  });

  test('inbox reports price matches and ending cover', () {
    final notices = buildInbox(
      now: _now,
      gadgets: [
        _gadget('a', prices: {90: 100, 10: 80}),
      ],
      alerts: const [],
      orders: [_order(daysAgo: 20)],
      claims: const [],
      devices: [_device(monthsAgo: 23)],
      tradeIns: const [],
    );
    final titles = notices.map((n) => n.title);
    expect(titles, contains(r'$20.00 back for you'));
    expect(titles, contains('Phone: cover ends soon'));
  });
}
