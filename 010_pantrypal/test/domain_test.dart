import 'package:flutter_test/flutter_test.dart';
import 'package:pantrypal/domain/activity.dart';
import 'package:pantrypal/domain/catalog.dart';
import 'package:pantrypal/domain/idea.dart';
import 'package:pantrypal/domain/idea_book.dart';
import 'package:pantrypal/domain/insights.dart';
import 'package:pantrypal/domain/pantry_event.dart';
import 'package:pantrypal/domain/pantry_item.dart';
import 'package:pantrypal/domain/shopping.dart';
import 'package:pantrypal/domain/stocktake.dart';

final _today = DateTime(2026, 5, 10);

Batch _batch(String id, int quantity, int days, {DateTime? openedOn}) => Batch(
  id: id,
  quantity: quantity,
  addedOn: _today,
  expiresOn: DateTime(2026, 5, 10 + days),
  openedOn: openedOn,
);

PantryItem _item({
  String id = 'i',
  String name = 'Rice',
  List<Batch> batches = const [],
  int minimum = 1,
  int target = 4,
  int? openDays,
}) => PantryItem(
  id: id,
  name: name,
  group: FoodGroup.dryGoods,
  art: 'bag',
  spotId: 's',
  unit: 'packs',
  minimum: minimum,
  target: target,
  shelfDays: 30,
  openDays: openDays,
  price: 200,
  batches: batches,
);

PantryEvent _event(
  EventKind kind,
  int value,
  DateTime at, {
  String name = 'A',
}) => PantryEvent(
  id: '$kind$at$value',
  kind: kind,
  itemId: 'i',
  itemName: name,
  group: FoodGroup.dairy,
  quantity: 1,
  unit: 'packs',
  value: value,
  at: at,
  by: 'Alex',
  reason: kind == EventKind.wasted ? 'Expired' : '',
);

void main() {
  var next = 0;
  String id() => 'n${next++}';

  group('freshness', () {
    test('follows calendar days', () {
      final expiry = DateTime(2026, 5, 10);
      expect(freshnessOf(expiry, DateTime(2026, 5, 11), 5), Freshness.expired);
      expect(freshnessOf(expiry, DateTime(2026, 5, 10, 23), 5), Freshness.soon);
      expect(freshnessOf(expiry, DateTime(2026, 5, 5), 5), Freshness.soon);
      expect(freshnessOf(expiry, DateTime(2026, 5, 4), 5), Freshness.fresh);
      expect(_item().freshness(_today, 5), isNull);
    });

    test('opening shortens life but never extends it', () {
      final item = _item(openDays: 3);
      expect(
        item.expiryOf(_batch('a', 1, 20, openedOn: _today)),
        DateTime(2026, 5, 13),
      );
      expect(
        item.expiryOf(_batch('a', 1, 1, openedOn: _today)),
        DateTime(2026, 5, 11),
      );
    });
  });

  group('batches', () {
    test('are used oldest first across dates', () {
      final item = _item(batches: [_batch('new', 3, 20), _batch('old', 2, 2)]);
      final after = item.use(3);
      expect(after.batches.single.id, 'new');
      expect(after.quantity, 2);
      expect(item.use(99).batches, isEmpty);
    });

    test('merge when the date matches and nothing is open', () {
      final item = _item(batches: [_batch('a', 1, 5)]);
      expect(item.add(_batch('b', 2, 5)).batches.single.quantity, 3);
      expect(item.add(_batch('b', 2, 6)).batches, hasLength(2));
      expect(item.add(_batch('b', 0, 6)), item);
      final open = _item(batches: [_batch('a', 1, 5, openedOn: _today)]);
      expect(open.add(_batch('b', 2, 5)).batches, hasLength(2));
    });

    test('opening splits one unit off and happens once', () {
      final item = _item(batches: [_batch('a', 3, 20)], openDays: 2);
      final opened = item.open('a', _today, id);
      expect(opened.quantity, 3);
      expect(opened.byExpiry.first.quantity, 1);
      expect(opened.nextExpiry, DateTime(2026, 5, 12));
      final openId = opened.byExpiry.first.id;
      expect(opened.open(openId, _today, id), opened);
    });
  });

  group('shopping', () {
    test('low items are suggested up to their target', () {
      final low = _item(batches: [_batch('a', 1, 5)]);
      final lines = buildShoppingList([low], const []);
      expect(lines.single.entry.quantity, 3);
      expect(lines.single.isStored, isFalse);
      expect(lines.single.cost, 600);
      final stocked = low.add(_batch('b', 1, 6));
      expect(buildShoppingList([stocked], const []), isEmpty);
    });

    test('an entry replaces the suggestion, skipping hides it', () {
      final low = _item();
      final entry = suggestionFor(low, id: 'e').copyWith(quantity: 9);
      expect(buildShoppingList([low], [entry]).single.entry.quantity, 9);
      expect(
        buildShoppingList([low], [entry.copyWith(skipped: true)]),
        isEmpty,
      );
    });
  });

  test('stocktake uses the oldest or adds the difference', () {
    final item = _item(batches: [_batch('a', 2, 2), _batch('b', 2, 9)]);
    final other = _item(id: 'x', batches: [_batch('c', 1, 1)]);
    final changes = corrections([item, other], {'i': 1, 'x': 1});
    expect(changes.single.difference, -3);
    expect(changes.single.apply(_today, id).batches.single.id, 'b');
    final more = StockCorrection(item, 6).apply(_today, id);
    expect(more.quantity, 6);
    expect(more.batches.last.expiresOn, DateTime(2026, 6, 9));
  });

  test('insights split months and compute the waste rate', () {
    final data = PantryInsights.from([
      _event(EventKind.bought, 1000, DateTime(2026, 5, 1)),
      _event(EventKind.used, 900, DateTime(2026, 5, 2)),
      _event(EventKind.wasted, 100, DateTime(2026, 4, 30, 22), name: 'Milk'),
      _event(EventKind.wasted, 5000, DateTime(2025)),
    ], _today);
    expect(data.thisMonth.bought, 1000);
    expect(data.thisMonth.wasted, 0);
    expect(data.wastedTotal, 100);
    expect(data.wasteRate, 0.1);
    expect(data.mostWasted, 'Milk');
    expect(data.daysWithoutWaste, 10);
  });

  test('budget spreads the rest over the remaining days', () {
    final status = BudgetStatus.of(32000, 10000, _today);
    expect(status.daysLeft, 22);
    expect(status.perDay, 1000);
    expect(BudgetStatus.of(1000, 1500, _today).perDay, 0);
    expect(BudgetStatus.of(1000, 0, DateTime(2028, 2, 29)).daysLeft, 1);
  });

  test('ideas favour food that expires soon and ignore expired food', () {
    final eggs = _item(id: 'e', name: 'Eggs', batches: [_batch('a', 4, 20)]);
    final banana = _item(
      id: 'b',
      name: 'Bananas',
      batches: [_batch('b', 2, 1)],
    );
    final milk = _item(id: 'm', name: 'Milk', batches: [_batch('c', 1, -1)]);
    final matches = matchIdeas(ideaBook, [eggs, banana, milk], _today, 5);
    expect(matches.first.urgent, 1);
    expect(matches.first.available.map((i) => i.name), contains('Bananas'));
    expect(matches.expand((IdeaMatch m) => m.available), isNot(contains(milk)));
  });

  test('inbox lists expired food before low stock', () {
    final activity = buildActivity(
      items: [
        _item(id: 'low'),
        _item(id: 'old', batches: [_batch('a', 5, -1)]),
        _item(id: 'today', batches: [_batch('b', 5, 0)]),
      ],
      budget: BudgetStatus.of(1000, 950, _today),
      soonDays: 3,
      now: _today,
    );
    expect(activity.map((a) => a.kind), [
      ActivityKind.expired,
      ActivityKind.today,
      ActivityKind.low,
      ActivityKind.budget,
    ]);
  });

  test('catalogue entries are complete and unique', () {
    expect({for (final p in catalog) p.name}, hasLength(catalog.length));
    expect(catalog.every((p) => p.price > 0 && p.shelfDays > 0), isTrue);
  });
}
