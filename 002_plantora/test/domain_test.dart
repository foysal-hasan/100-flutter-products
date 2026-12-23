import 'package:plantora/domain/care_schedule.dart';
import 'package:plantora/domain/cart.dart';
import 'package:plantora/domain/doctor.dart';
import 'package:plantora/domain/garden.dart';
import 'package:plantora/domain/notice.dart';
import 'package:plantora/domain/order.dart';
import 'package:plantora/domain/plant.dart';
import 'package:plantora/domain/space.dart';
import 'package:plantora/domain/store_policy.dart';

import 'support/test_app.dart';

Plant _species({int light = 2, int humidity = 2, int stock = 5}) => Plant(
  id: 's',
  name: 'Monstera',
  latin: 'Monstera deliciosa',
  care: CareLevel.easy,
  form: PlantForm.split,
  price: 20,
  light: light,
  waterDays: 10,
  feedDays: 30,
  humidity: humidity,
  petSafe: false,
  potColor: 0xFF000000,
  description: '',
  tip: '',
  stock: stock,
);

GardenPlant _plant({int potCm = 12, String? spaceId, DateTime? acquired}) =>
    GardenPlant(
      id: 'g',
      speciesId: 's',
      nickname: 'Monty',
      potCm: potCm,
      acquiredAt: acquired ?? DateTime(2026, 4),
      spaceId: spaceId,
    );

CareEvent _event(CareKind kind, DateTime at) =>
    CareEvent(id: '$kind$at', plantId: 'g', kind: kind, at: at);

CareSchedule _schedule({
  List<CareEvent> events = const [],
  Plant? species,
  List<Space> spaces = const [],
  bool isSouthern = false,
  DateTime? now,
}) => CareSchedule(
  species: [species ?? _species()],
  spaces: spaces,
  events: events,
  isSouthern: isSouthern,
  now: now ?? DateTime(2026, 4, 10),
);

CartLine _line(
  String id, {
  double price = 20,
  int quantity = 1,
  bool isPlant = true,
}) => CartLine(
  id: id,
  productId: 's',
  name: 'Item',
  variant: '',
  unitPrice: price,
  isPlant: isPlant,
  quantity: quantity,
);

Order _order({double discount = 0, List<CartLine>? lines}) => Order(
  id: 'o',
  placedAt: DateTime(2026, 4, 6, 10),
  deliveryDay: DateTime(2026, 4, 9),
  lines: lines ?? [_line('a')],
  subtotal: 100,
  discount: discount,
  shipping: 0,
  recipient: 'Ana',
  address: 'Here',
);

void main() {
  group('care schedule', () {
    final spring = DateTime(2026, 4, 10);
    final winter = DateTime(2026, 1, 10);

    test('watering slows in winter and speeds up in summer', () {
      final schedule = _schedule();
      expect(schedule.waterInterval(_plant(), spring), 10);
      expect(schedule.waterInterval(_plant(), winter), 14);
      expect(schedule.waterInterval(_plant(), DateTime(2026, 7)), 9);
    });

    test('hemisphere flips the seasons', () {
      expect(seasonOf(winter), Season.winter);
      expect(seasonOf(winter, isSouthern: true), Season.summer);
      expect(seasonOf(DateTime(2026, 6), isSouthern: true), Season.winter);
    });

    test('a dark spot and a large pot stretch the interval', () {
      const hall = Space(id: 'h', name: 'Hall', light: 1, humidity: 2);
      final schedule = _schedule(spaces: [hall]);
      expect(schedule.waterInterval(_plant(spaceId: 'h'), spring), 12);
      expect(schedule.waterInterval(_plant(potCm: 24), spring), 12);
    });

    test('due dates follow the latest event, not the order of the log', () {
      final schedule = _schedule(
        events: [
          _event(CareKind.water, DateTime(2026, 4, 12, 23, 50)),
          _event(CareKind.water, DateTime(2026, 4, 2)),
        ],
      );
      expect(schedule.dueOn(_plant(), CareKind.water), DateTime(2026, 4, 22));
    });

    test('feeding waits for spring', () {
      final schedule = _schedule(
        events: [_event(CareKind.feed, DateTime(2026, 11, 20))],
      );
      expect(schedule.dueOn(_plant(), CareKind.feed), DateTime(2027, 3));
    });

    test('a feed missed in autumn is not late during winter', () {
      final schedule = _schedule(
        events: [_event(CareKind.feed, DateTime(2026, 9))],
        now: DateTime(2026, 12, 24),
      );
      expect(schedule.dueOn(_plant(), CareKind.feed), DateTime(2027, 3));
    });

    test('misting is only for humid plants in dry rooms', () {
      const bath = Space(id: 'b', name: 'Bath', light: 2, humidity: 3);
      final fern = _species(humidity: 3);
      final schedule = _schedule(species: fern, spaces: [bath]);
      expect(schedule.dueOn(_plant(), CareKind.mist), isNotNull);
      expect(schedule.dueOn(_plant(spaceId: 'b'), CareKind.mist), isNull);
      expect(_schedule().dueOn(_plant(), CareKind.mist), isNull);
    });

    test('snoozing moves a task but never brings it forward', () {
      final plant = _plant();
      final later = plant.snooze(CareKind.water, DateTime(2026, 4, 20));
      final earlier = plant.snooze(CareKind.water, DateTime(2026, 4, 3));
      final schedule = _schedule();
      expect(schedule.dueOn(later, CareKind.water), DateTime(2026, 4, 20));
      expect(schedule.dueOn(earlier, CareKind.water), DateTime(2026, 4, 11));
    });

    test('calendar days ignore hours', () {
      expect(
        daysBetween(DateTime(2026, 4, 1, 23, 59), DateTime(2026, 4, 2)),
        1,
      );
    });

    test('holiday waterings include both ends', () {
      final dates = _schedule().wateringsBetween(
        _plant(),
        DateTime(2026, 4, 11),
        DateTime(2026, 4, 21),
      );
      expect(dates, [DateTime(2026, 4, 11), DateTime(2026, 4, 21)]);
    });

    test('on-time rate needs two waterings and forgives one day', () {
      double? rate(List<int> days) => _schedule(
        events: [
          for (final day in days)
            _event(CareKind.water, DateTime(2026, 4, day)),
        ],
      ).onTimeRate([_plant()], DateTime(2026, 3));
      expect(rate([1]), isNull);
      expect(rate([1, 12]), 1);
      expect(rate([1, 12, 28]), 0.5);
    });
  });

  test('space match punishes darkness more than sun', () {
    const dark = Space(id: 'd', name: 'Dark', light: 1, humidity: 2);
    const right = Space(id: 'r', name: 'Right', light: 2, humidity: 2);
    const sunny = Space(id: 's', name: 'Sunny', light: 3, humidity: 2);
    final ranked = SpaceMatch.rank([dark, sunny, right], _species());
    expect(ranked.map((m) => m.space.id), ['r', 's', 'd']);
    expect(ranked.first.score, 100);
    expect(ranked.first.verdict, MatchVerdict.great);
  });

  test('doctor weighs the care log', () {
    final now = DateTime(2026, 4, 28);
    List<Diagnosis> run(List<CareEvent> events) => diagnose(
      symptom: Symptom.yellowLeaves,
      plant: _plant(),
      schedule: _schedule(events: events),
      now: now,
    );
    final soaked = run([
      for (var day = 1; day < 28; day += 3)
        _event(CareKind.water, DateTime(2026, 4, day)),
    ]);
    expect(soaked.first.cause, Cause.overwatering);
    expect(soaked.first.likelihood, 80);
    expect(run(const []).first.likelihood, lessThan(80));
  });

  test('plants arrive Tuesday to Friday, with a 14:00 cutoff', () {
    final monday = DateTime(2026, 4, 6, 13, 59);
    expect(deliveryDays(monday).first, DateTime(2026, 4, 7));
    expect(deliveryDays(DateTime(2026, 4, 6, 14)).first, DateTime(2026, 4, 8));
    expect(
      deliveryDays(DateTime(2026, 4, 9, 15)).first,
      DateTime(2026, 4, 14),
      reason: 'Thursday afternoon skips the weekend',
    );
    for (final day in deliveryDays(monday, count: 20)) {
      expect(day.weekday, inInclusiveRange(2, 5));
    }
  });

  group('basket', () {
    test('delivery, rounding and promo', () {
      expect(CartSummary.of([_line('a')]).shipping, 7.5);
      expect(CartSummary.of([_line('a', price: 80)]).shipping, 0);
      expect(CartSummary.of(const []).total, 0);
      expect(
        CartSummary.of([_line('a', price: 9.99)], discountRate: 0.1).discount,
        1,
      );
      expect(promoRate(' grow10 '), 0.10);
      expect(promoRate('x'), isNull);
    });

    test('stock is shared between pot sizes', () {
      final lines = [_line('a', quantity: 3), _line('b', quantity: 3)];
      expect(
        lineProblem(lines.first, lines, _species(stock: 5)),
        'Only 5 left',
      );
      expect(lineProblem(lines.first, lines, _species(stock: 6)), isNull);
      expect(lineProblem(lines.first, lines, null), 'No longer available');
    });
  });

  group('order', () {
    test('packs the day before delivery', () {
      final order = _order();
      expect(order.stageAt(DateTime(2026, 4, 8, 13)), OrderStage.placed);
      expect(order.canCancel(DateTime(2026, 4, 8, 13)), isTrue);
      expect(order.canCancel(DateTime(2026, 4, 8, 14)), isFalse);
      expect(order.isDeliveredAt(DateTime(2026, 4, 9, 13)), isTrue);
    });

    test('guarantee covers delivered plants once, for 14 days', () {
      final order = _order();
      final line = order.lines.first;
      final inside = DateTime(2026, 4, 20);
      expect(order.canClaim(line, DateTime(2026, 4, 9)), isFalse);
      expect(order.canClaim(line, inside), isTrue);
      expect(order.canClaim(line, order.guaranteedUntil), isFalse);
      expect(order.canClaim(_line('a', isPlant: false), inside), isFalse);
      final claimed = order.copyWith(
        claims: [
          Claim(
            lineId: 'a',
            problem: ClaimProblem.broken,
            resolution: ClaimResolution.refund,
            at: inside,
            note: '',
          ),
        ],
      );
      expect(claimed.canClaim(line, inside), isFalse);
      expect(claimed.canPlant(line, inside), isFalse);
    });

    test('refund carries its share of the discount', () {
      expect(_order(discount: 15).refundFor(_line('a', price: 33.33)), 28.33);
    });
  });

  test('inbox lists late care and guarantees that end soon', () {
    final notices = buildInbox(
      now: DateTime(2026, 4, 21, 12),
      schedule: _schedule(),
      plants: [_plant()],
      orders: [_order()],
    );
    expect(notices.map((n) => n.title), contains('Water Monty'));
    expect(notices.where((n) => n.id.startsWith('guarantee')), hasLength(1));
  });

  test('sitter sheet names plants, places and dates', () {
    final text = sitterSheet(
      schedule: _schedule(),
      plants: [_plant()],
      from: DateTime(2026, 4, 10),
      until: DateTime(2026, 4, 15),
    );
    expect(text, contains('Monty (Monstera)'));
    expect(text, contains('Sat, 11 Apr'));
  });
}
