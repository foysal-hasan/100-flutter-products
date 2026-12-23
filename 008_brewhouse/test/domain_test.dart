import 'package:brewhouse/domain/activity.dart';
import 'package:brewhouse/domain/bag_quote.dart';
import 'package:brewhouse/domain/caffeine.dart';
import 'package:brewhouse/domain/coffee_pass.dart';
import 'package:brewhouse/domain/drink_config.dart';
import 'package:brewhouse/domain/gift.dart';
import 'package:brewhouse/domain/loyalty.dart';
import 'package:brewhouse/domain/menu_item.dart';
import 'package:brewhouse/domain/pickup_order.dart';
import 'package:brewhouse/domain/store.dart';
import 'package:brewhouse/domain/wallet.dart';
import 'package:flutter_test/flutter_test.dart';

MenuItem _item(
  String id,
  int price, {
  String category = 'Espresso',
  bool takesMilk = true,
}) => MenuItem(
  id: id,
  name: id,
  category: category,
  note: '',
  description: '',
  price: price,
  color: 0,
  art: 'flat',
  caffeine: 130,
  kcal: 5,
  takesMilk: takesMilk,
);

final _latte = _item('latte', 400);
final _filter = _item('filter', 300, category: 'Filter', takesMilk: false);
final _bun = _item('bun', 350, category: MenuItem.food, takesMilk: false);
const _small = DrinkConfig(size: CupSize.small);
final _now = DateTime(2026, 12, 16, 9);

PickupOrder _order({
  int cups = 1,
  int reward = 0,
  int pass = 0,
  DateTime? placedAt,
  DateTime? pickupAt,
  DateTime? cancelledAt,
  int caffeine = 100,
}) => PickupOrder(
  id: 'o$cups$placedAt',
  code: 'B-1',
  lines: [
    OrderLine(
      itemId: 'latte',
      name: 'Latte',
      summary: '',
      isDrink: true,
      config: _small,
      quantity: cups,
      total: 400 * cups,
      caffeine: caffeine,
    ),
  ],
  subtotal: 400 * cups,
  rewardDiscount: reward,
  passDiscount: pass,
  payment: PaymentMethod.wallet,
  storeId: 's',
  storeName: 'Store',
  placedAt: placedAt ?? _now,
  pickupAt: pickupAt ?? (placedAt ?? _now).add(const Duration(minutes: 10)),
  prepMinutes: 5,
  cancelledAt: cancelledAt,
);

const _store = Store(
  id: 's',
  name: 'Store',
  street: '',
  about: '',
  distanceKm: 1,
  weekdayHours: (7 * 60, 18 * 60),
  weekendHours: (9 * 60, 9 * 60),
  queue: 2,
  amenities: [],
  color: 0,
  mapX: 0,
  mapY: 0,
);

void main() {
  group('drink', () {
    test('options change price, caffeine and calories', () {
      final line = BagLine(
        item: _latte,
        quantity: 2,
        config: const DrinkConfig(
          size: CupSize.large,
          milk: Milk.oat,
          syrup: Syrup.vanilla,
          extraShots: 1,
        ),
      );
      expect(line.unitPrice, 400 + 110 + 50 + 45 + 80);
      expect(line.total, 1370);
      expect(line.caffeine, 234);
      expect(line.isDairyFree, isTrue);
      final decaf = line.copyWith(config: line.config.copyWith(decaf: true));
      expect(decaf.caffeine, 7);
    });

    test('milk is ignored for drinks without it', () {
      final line = BagLine(
        item: _filter,
        config: const DrinkConfig(size: CupSize.small, milk: Milk.oat),
      );
      expect(line.unitPrice, 300);
      expect(line.isDairyFree, isTrue);
    });

    test('bag merges equal lines, also after editing', () {
      final a = BagLine(item: _latte, config: _small);
      final b = BagLine(item: _latte);
      final bag = <BagLine>[].plus(a).plus(b).plus(a);
      expect(bag, hasLength(2));
      expect(bag.cups, 3);
      final edited = bag.withLine(1, a);
      expect(edited.single.quantity, 3);
      expect(bag.withQuantity(0, 0), hasLength(1));
      expect(bag.withQuantity(0, 99).first.quantity, BagLine.maxQuantity);
    });
  });

  group('loyalty', () {
    test('rewards spend eight stamps and free cups earn none', () {
      expect(Loyalty.balance([_order(cups: 9)]), 9);
      expect(
        Loyalty.balance([_order(cups: 9), _order(cups: 2, reward: 400)]),
        2,
      );
      expect(Loyalty.earned(_order(pass: 400)), 0);
      expect(Loyalty.earned(_order(cups: 3, cancelledAt: _now)), 0);
      expect(Loyalty.canRedeem(7), isFalse);
    });
  });

  group('coffee pass', () {
    final pass = CoffeePass(
      id: 'p',
      plan: PassPlan.filter,
      startsAt: DateTime(2026, 12),
    );
    final bag = [
      BagLine(item: _latte, config: _small),
      BagLine(item: _filter, config: _small, quantity: 2),
      BagLine(item: _bun),
    ];

    test('covers one eligible cup per day', () {
      expect(pass.discountFor(bag, _now, const []), 300);
      final used = [_order(pass: 300)];
      expect(pass.discountFor(bag, _now, used), 0);
      final tomorrow = _now.add(const Duration(days: 1));
      expect(pass.discountFor(bag, tomorrow, used), 300);
      expect(pass.discountFor([bag.first], _now, const []), 0);
    });

    test('ends after thirty days', () {
      expect(pass.endsAt, DateTime(2026, 12, 31));
      expect(pass.isActiveAt(DateTime(2026, 12, 30, 23)), isTrue);
      expect(pass.isActiveAt(DateTime(2026, 12, 31)), isFalse);
      expect(pass.daysLeftAt(_now), 15);
    });

    test('reward and pass never pay for the same cup', () {
      final quote = BagQuote.of(
        [BagLine(item: _filter, config: _small)],
        useReward: true,
        pickupAt: _now,
        pass: pass,
      );
      expect(quote.passDiscount, 300);
      expect(quote.rewardDiscount, 0);
      final both = BagQuote.of(
        bag,
        useReward: true,
        pickupAt: _now,
        pass: pass,
      );
      expect(both.rewardDiscount, 400);
      expect(both.total, 400 + 600 + 350 - 300 - 400);
    });
  });

  group('store', () {
    test('first pickup waits for the queue, then every ten minutes', () {
      final times = _store.pickupTimes(DateTime(2026, 12, 16, 9, 2), 2);
      expect(times.first, DateTime(2026, 12, 16, 9, 10));
      expect(times[1], DateTime(2026, 12, 16, 9, 20));
      expect(times.last, DateTime(2026, 12, 16, 18));
    });

    test('offers the next opening day after closing', () {
      final friday = DateTime(2026, 12, 18, 19);
      expect(_store.isOpenAt(friday), isFalse);
      expect(_store.nextOpening(friday), DateTime(2026, 12, 21, 7));
      expect(_store.pickupTimes(friday, 1).first, DateTime(2026, 12, 21, 7, 7));
      expect(
        _store.pickupTimes(DateTime(2026, 12, 18, 17, 58), 1).first.day,
        21,
      );
    });
  });

  test('order stages keep a minute to cancel', () {
    final order = _order(pickupAt: _now.add(const Duration(minutes: 5)));
    DateTime at(int seconds) => _now.add(Duration(seconds: seconds));
    expect(order.canCancelAt(at(59)), isTrue);
    expect(order.stageAt(at(60)), OrderStage.brewing);
    expect(order.stageAt(at(300)), OrderStage.ready);
    expect(
      order.stageAt(at(301).add(PickupOrder.collectWindow)),
      OrderStage.collected,
    );
  });

  test('wallet limits and bonus', () {
    expect(Wallet.bonusFor(4999), 0);
    expect(Wallet.bonusFor(5000), 300);
    expect(Wallet.topUpProblem(499, 0), isNotNull);
    expect(Wallet.topUpProblem(5000, 44700), isNull);
    expect(Wallet.topUpProblem(5000, 44701), isNotNull);
  });

  test('gifts are redeemed once by the recipient', () {
    Gift gift({required bool incoming}) => Gift(
      id: 'g',
      code: 'A',
      amount: 500,
      person: 'Noor',
      message: '',
      createdAt: _now,
      isIncoming: incoming,
    );
    expect(gift(incoming: true).redeemProblem(_now), isNull);
    expect(gift(incoming: false).redeemProblem(_now), isNotNull);
    expect(gift(incoming: true).redeem(_now).redeemProblem(_now), isNotNull);
    expect(
      gift(incoming: true).redeemProblem(_now.add(const Duration(days: 366))),
      'This code has expired',
    );
    expect(Gift.codeFrom(12345), matches(RegExp(r'^[A-Z2-9]{4}-[A-Z2-9]{4}$')));
  });

  test('caffeine halves every five hours', () {
    final log = CaffeineLog([(at: _now, mg: 200, name: 'A')]);
    expect(log.levelAt(_now.subtract(const Duration(hours: 1))), 0);
    expect(log.levelAt(_now.add(const Duration(hours: 5))), closeTo(100, 0.01));
    expect(log.calmAt(_now), _now.add(const Duration(hours: 10)));
    expect(log.calmAt(_now.add(const Duration(hours: 11))), isNull);
  });

  test('inbox announces a reward once it is reached', () {
    final activity = buildActivity(
      orders: [
        _order(cups: 5, placedAt: DateTime(2026, 12, 1)),
        _order(cups: 4, placedAt: DateTime(2026, 12, 2)),
        _order(cups: 1, placedAt: DateTime(2026, 12, 3)),
      ],
      wallet: const [],
      gifts: const [],
      pass: null,
      now: _now,
    );
    final rewards = activity.where((a) => a.kind == ActivityKind.reward);
    expect(rewards.single.at, DateTime(2026, 12, 2));
    expect(activity.where((a) => a.kind == ActivityKind.wallet), hasLength(1));
  });
}
