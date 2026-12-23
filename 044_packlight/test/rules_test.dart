import 'package:flutter_test/flutter_test.dart';
import 'package:packlight/domain/checks.dart';
import 'package:packlight/domain/gear.dart';
import 'package:packlight/domain/generator.dart';
import 'package:packlight/domain/insights.dart';
import 'package:packlight/domain/reminders.dart';
import 'package:packlight/domain/trip.dart';
import 'package:packlight/domain/weight.dart';

const cabin = Luggage(
  id: 'cabin',
  name: 'Roller',
  kind: LuggageKind.carryOn,
  limitGrams: 3000,
  tareGrams: 1000,
);
const hold = Luggage(
  id: 'hold',
  name: 'Duffel',
  kind: LuggageKind.checked,
  limitGrams: 10000,
);

PackItem item(
  String id, {
  int grams = 500,
  int quantity = 1,
  String? bag = 'cabin',
  int ml = 0,
  Restriction rule = Restriction.none,
  bool isWorn = false,
  bool isLastMinute = false,
  ItemCategory category = ItemCategory.clothing,
  bool? wasUsed,
}) => PackItem(
  id: id,
  name: id,
  category: category,
  grams: grams,
  quantity: quantity,
  luggageId: bag,
  millilitres: ml,
  restriction: rule,
  isWorn: isWorn,
  isLastMinute: isLastMinute,
  wasUsed: wasUsed,
);

Trip trip({
  List<PackItem> items = const [],
  List<Luggage> luggage = const [cabin, hold],
  List<PrepTask> tasks = const [],
  bool isReviewed = false,
  DateTime? departs,
  String id = 't',
}) => Trip(
  id: id,
  name: 'Trip',
  type: 'Beach',
  departs: departs ?? DateTime(2026, 5, 10),
  nights: 3,
  luggage: luggage,
  items: items,
  tasks: tasks,
  isReviewed: isReviewed,
);

void main() {
  group('weight', () {
    test('counts quantities and the empty bag, but not worn things', () {
      final t = trip(
        items: [
          item('shirt', grams: 200, quantity: 3),
          item('boots', grams: 1200, isWorn: true),
        ],
      );
      expect(t.gramsOf(cabin), 1600);
      expect(t.spareOf(cabin), 1400);
      expect(t.itemGrams, 600);
    });

    test('units convert both ways', () {
      expect(WeightUnit.metric.large(8400), '8.4 kg');
      expect(WeightUnit.imperial.large(4536), '10.0 lb');
      expect(WeightUnit.imperial.toGrams(10), 4536);
      expect(WeightUnit.metric.small(999), '999 g');
      expect(WeightUnit.metric.small(1000), '1.0 kg');
    });

    test('removing a bag moves its contents, the last bag stays', () {
      final t = trip(items: [item('a', bag: 'hold')]).withoutBag('hold');
      expect(t.luggage, [cabin]);
      expect(t.items.single.luggageId, 'cabin');
      expect(t.withoutBag('cabin').luggage, [cabin]);
    });
  });

  group('airport check', () {
    List<IssueKind> kinds(Trip t) => [for (final i in checkTrip(t)) i.kind];

    test('finds liquids, batteries, blades and loose things', () {
      final t = trip(
        items: [
          item('sunscreen', ml: 101, grams: 10),
          item('soap', ml: 100, grams: 10),
          item('knife', rule: Restriction.holdOnly, grams: 10),
          item('battery', rule: Restriction.cabinOnly, bag: 'hold'),
          item('hat', bag: null),
        ],
      );
      expect(kinds(t), [
        IssueKind.bigLiquid,
        IssueKind.holdOnly,
        IssueKind.cabinOnly,
        IssueKind.noBag,
      ]);
    });

    test('small liquids may not exceed one litre together', () {
      Trip bottles(int n) =>
          trip(items: [item('b', ml: 100, quantity: n, grams: 1)]);
      expect(kinds(bottles(10)), isEmpty);
      expect(kinds(bottles(11)), [IssueKind.liquidTotal]);
    });

    test('fixes move things where they belong', () {
      var t = trip(
        items: [
          item('knife', rule: Restriction.holdOnly, grams: 10),
          item('battery', rule: Restriction.cabinOnly, bag: 'hold', grams: 10),
        ],
      );
      while (checkTrip(t).isNotEmpty) {
        t = fixIssue(t, checkTrip(t).first)!;
      }
      expect(t.items.map((i) => i.luggageId), ['hold', 'cabin']);
    });

    test('without a hold bag a big liquid needs a decision', () {
      final t = trip(luggage: const [cabin], items: [item('gel', ml: 200)]);
      expect(fixIssue(t, checkTrip(t).first), isNull);
    });
  });

  group('rebalancing', () {
    test('moves the heaviest allowed things until the bag fits', () {
      final t = trip(
        items: [
          item('laptop', grams: 1500, rule: Restriction.cabinOnly),
          item('jeans', grams: 700),
          item('shirt', grams: 200),
        ],
      );
      final fixed = rebalance(t, cabin)!;
      expect(fixed.spareOf(cabin), greaterThanOrEqualTo(0));
      expect(fixed.bag('cabin'), cabin);
      expect(
        {for (final i in fixed.items) i.name: i.luggageId},
        {'laptop': 'cabin', 'jeans': 'hold', 'shirt': 'cabin'},
      );
    });

    test('gives up when nothing may move', () {
      final t = trip(
        items: [item('laptop', grams: 2500, rule: Restriction.cabinOnly)],
      );
      expect(rebalance(t, cabin), isNull);
    });
  });

  group('generator', () {
    TripPlan plan({
      String type = 'City break',
      int nights = 4,
      int low = 12,
      int high = 20,
      int laundry = 7,
    }) => TripPlan(
      type: type,
      nights: nights,
      low: low,
      high: high,
      laundryEvery: laundry,
    );

    int? quantity(TripPlan p, String name) => generateItems(
      p,
      luggage: const [cabin, hold],
    ).where((i) => i.name == name).firstOrNull?.quantity;

    test('clothes follow the nights until laundry day', () {
      expect(quantity(plan(), 'Socks'), 5);
      expect(quantity(plan(nights: 14), 'Socks'), 8);
      expect(quantity(plan(nights: 14, laundry: 4), 'Socks'), 5);
      expect(quantity(plan(nights: 0), 'Socks'), 1);
    });

    test('temperature decides on layers', () {
      expect(quantity(plan(low: 2), 'Down jacket'), 1);
      expect(quantity(plan(low: 3), 'Down jacket'), isNull);
      expect(quantity(plan(high: 24), 'Shorts'), isNotNull);
      expect(quantity(plan(high: 23), 'Shorts'), isNull);
    });

    test('a generated list passes the bag rules', () {
      final t = trip(
        items: generateItems(
          plan(type: 'Hiking'),
          luggage: const [cabin, hold],
        ),
      );
      expect(
        checkTrip(t).where((i) => i.kind != IssueKind.overweight),
        isEmpty,
      );
    });

    test('owned gear brings its real weight', () {
      final items = generateItems(
        plan(),
        luggage: const [cabin],
        closet: const [
          Gear(
            id: 'g',
            name: 'day bag',
            category: ItemCategory.gear,
            grams: 145,
          ),
        ],
      );
      final bag = items.firstWhere((i) => i.name == 'Day bag');
      expect(bag.grams, 145);
      expect(bag.gearId, 'g');
    });

    test('things never used on two trips are left out', () {
      Trip past(String id) => trip(
        id: id,
        isReviewed: true,
        items: [item('Sleepwear', wasUsed: false)],
      );
      List<String> names(List<Trip> trips) => generateItems(
        plan(),
        luggage: const [cabin],
        trips: trips,
      ).map((i) => i.name).toList();
      expect(names([past('1')]), contains('Sleepwear'));
      expect(names([past('1'), past('2')]), isNot(contains('Sleepwear')));
      expect(skippedItems(plan(), [past('1'), past('2')]), ['Sleepwear']);
    });
  });

  test('medicine and documents are never dropped', () {
    Trip past(String id) => trip(
      id: id,
      isReviewed: true,
      items: [
        item('Medication', category: ItemCategory.health, wasUsed: false),
      ],
    );
    const plan = TripPlan(type: 'Beach', nights: 3, low: 20, high: 28);
    expect(skippedItems(plan, [past('1'), past('2')]), isEmpty);
    expect(PackingInsights([past('1')], DateTime(2026, 6)).neverUsed, isEmpty);
  });

  test('a review feeds the insights', () {
    final now = DateTime(2026, 6);
    final t = trip(
      items: [item('a', grams: 300), item('b', grams: 100)],
    ).reviewed({'a'});
    final insights = PackingInsights([t, trip(departs: DateTime(2027))], now);
    expect(insights.finished, [t]);
    expect(insights.usedShare, 0.5);
    expect(insights.wastedGrams, 100);
    expect(insights.neverUsed.single.$1, 'b');
    expect(insights.estimateError, isNull);
    final weighed = t.withBag(cabin.copyWith(measuredGrams: 1540));
    expect(PackingInsights([weighed], now).estimateError, closeTo(0.1, 0.001));
  });

  test('gear sorts by use and filters by note', () {
    const all = [
      Gear(
        id: '1',
        name: 'Fleece',
        category: ItemCategory.clothing,
        grams: 340,
        note: 'grey',
      ),
      Gear(id: '2', name: 'Camera', category: ItemCategory.tech, grams: 540),
    ];
    final used = trip(isReviewed: true, items: [item('fleece', wasUsed: true)]);
    expect(
      filterGear(all, sort: GearSort.mostUsed, trips: [used]).first.name,
      'Fleece',
    );
    expect(filterGear(all, sort: GearSort.heaviest).first.name, 'Camera');
    expect(filterGear(all, query: 'GREY'), hasLength(1));
  });

  group('reminders', () {
    List<ReminderKind> kinds(Trip t, DateTime now) => [
      for (final r in remindersFor([t], now: now)) r.kind,
    ];

    test('tasks appear on their day, packing within the lead time', () {
      final t = trip(
        items: [item('a')],
        tasks: const [PrepTask(id: 'k', title: 'Mail', daysBefore: 9)],
      );
      expect(kinds(t, DateTime(2026, 4, 30)), isEmpty);
      expect(kinds(t, DateTime(2026, 5)), [ReminderKind.task]);
      expect(kinds(t, DateTime(2026, 5, 3)), [
        ReminderKind.task,
        ReminderKind.pack,
      ]);
    });

    test('the last morning, the way home and the review have their moment', () {
      final t = trip(items: [item('charger', isLastMinute: true)]);
      expect(kinds(t, DateTime(2026, 5, 10, 6)), [ReminderKind.lastMinute]);
      expect(kinds(t, DateTime(2026, 5, 11)), isEmpty);
      expect(kinds(t, DateTime(2026, 5, 12)), [ReminderKind.goHome]);
      expect(kinds(t.startReturn(), DateTime(2026, 5, 12)), isEmpty);
      expect(kinds(t, DateTime(2026, 5, 14)), [ReminderKind.review]);
      expect(kinds(t.reviewed(const {}), DateTime(2026, 5, 14)), isEmpty);
    });
  });
}
