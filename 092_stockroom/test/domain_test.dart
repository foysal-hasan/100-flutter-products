import 'package:flutter_test/flutter_test.dart';
import 'package:stockroom/domain/access.dart';
import 'package:stockroom/domain/code39.dart';
import 'package:stockroom/domain/movement.dart';
import 'package:stockroom/domain/notice.dart';
import 'package:stockroom/domain/product.dart';
import 'package:stockroom/domain/purchase_order.dart';
import 'package:stockroom/domain/reorder.dart';
import 'package:stockroom/domain/report.dart';
import 'package:stockroom/domain/stock_count.dart';

final _now = DateTime(2026, 12, 20, 12);

Product product({
  String id = 'p',
  Map<String, int> stock = const {'l1': 5},
  int reorder = 10,
  double cost = 2,
  int pack = 1,
}) => Product(
  id: id,
  name: 'Bolt',
  sku: 'B-1',
  category: 'Tools',
  bin: 'A-1',
  stock: stock,
  reorderLevel: reorder,
  cost: cost,
  price: 3,
  supplierId: 's',
  packSize: pack,
);

Movement move(
  MovementType type,
  int quantity, {
  String id = 'm',
  String product = 'p',
  String? to,
  String reason = 'Sale',
  DateTime? date,
}) => Movement(
  id: id,
  productId: product,
  productName: 'Bolt',
  type: type,
  quantity: quantity,
  reason: reason,
  date: date ?? _now,
  locationId: 'l1',
  toLocationId: to,
);

PurchaseOrder order({
  OrderStatus status = OrderStatus.ordered,
  int received = 0,
}) => PurchaseOrder(
  id: 'o',
  number: 'PO-1009',
  supplierId: 's',
  locationId: 'l1',
  lines: [
    OrderLine(
      productId: 'p',
      name: 'Bolt',
      ordered: 10,
      received: received,
      unitCost: 4,
    ),
  ],
  createdAt: _now,
  expected: DateTime(2026, 12, 19),
  status: status,
);

void main() {
  test('movements change stock and never go negative', () {
    expect(move(MovementType.stockIn, 3).applyTo(product())?.quantity, 8);
    expect(move(MovementType.stockOut, 5).applyTo(product())?.quantity, 0);
    expect(move(MovementType.stockOut, 6).applyTo(product()), isNull);
    expect(move(MovementType.adjustment, -6).applyTo(product()), isNull);
  });

  test('transfers move units without changing the total', () {
    final moved = move(MovementType.transfer, 2, to: 'l2').applyTo(product())!;
    expect(moved.stock, {'l1': 3, 'l2': 2});
    expect(moved.quantity, 5);
    expect(move(MovementType.transfer, 2, to: 'l1').applyTo(product()), isNull);
    expect(move(MovementType.transfer, 2).applyTo(product()), isNull);
    expect(move(MovementType.transfer, 6, to: 'l2').applyTo(product()), isNull);
  });

  test('a reversal restores the previous stock', () {
    for (final m in [
      move(MovementType.stockIn, 3),
      move(MovementType.stockOut, 3),
      move(MovementType.transfer, 3, to: 'l2'),
      move(MovementType.adjustment, -3),
    ]) {
      final after = m.applyTo(product())!;
      final back = m.reversal(id: 'r', actor: 'A', now: _now).applyTo(after)!;
      expect(back.at('l1'), 5, reason: m.type.name);
      expect(back.quantity, 5);
    }
  });

  test('average cost weighs old and new stock', () {
    expect(product().averageCostAfter(5, 4), 3);
    expect(product(stock: const {}).averageCostAfter(5, 4), 4);
    expect(product(stock: const {'l1': 1}).averageCostAfter(2, 1), 1.3333);
  });

  test('stock history walks the ledger back', () {
    final history = stockHistory(
      product(),
      [
        move(MovementType.stockOut, 2),
        move(MovementType.stockIn, 4, date: DateTime(2026, 12, 19, 9)),
        move(MovementType.stockIn, 9, product: 'other'),
      ],
      _now,
      days: 3,
    );
    expect(history, [3, 7, 5]);
  });

  test('reorder counts open orders, demand and pack size', () {
    int suggest({int incoming = 0, double usage = 0, int pack = 1}) =>
        suggestedOrder(
          product(pack: pack),
          incoming: incoming,
          usage: usage,
          leadDays: 6,
        );
    expect(suggest(), 15);
    expect(suggest(pack: 6), 18);
    expect(suggest(incoming: 5), 10);
    expect(suggest(incoming: 6), 0);
    expect(suggest(usage: 2), 35);
  });

  test('usage ignores damage and old sales', () {
    final usage = dailyUsage('p', [
      move(MovementType.stockOut, 30),
      move(MovementType.stockOut, 90, reason: 'Damaged'),
      move(MovementType.stockOut, 90, date: DateTime(2026, 10)),
    ], _now);
    expect(usage, 1);
    expect(daysOfCover(product(), usage), 5);
    expect(daysOfCover(product(), 0), isNull);
  });

  test('receiving goes from partial to complete and rejects excess', () {
    final partial = order().receive({'p': 4});
    expect(partial.status, OrderStatus.partial);
    expect(partial.canCancel, isFalse);
    expect(partial.receive({'p': 6}).status, OrderStatus.received);
    expect(() => partial.receive({'p': 7}), throwsArgumentError);
    expect(() => partial.receive({'p': -1}), throwsArgumentError);
    expect(
      () => order(status: OrderStatus.draft).receive({'p': 1}),
      throwsStateError,
    );
    expect(order().isLate(_now), isTrue);
    expect(onOrder('p', [partial]), 6);
    expect(nextNumber(['PO-1009', 'PO-1002'], 'PO'), 'PO-1010');
  });

  test('count corrections carry the variance only', () {
    var count = StockCount(
      id: 'c',
      number: 'SC-1',
      locationId: 'l1',
      startedAt: _now,
      countedBy: 'A',
      lines: const [
        CountLine(productId: 'p', name: 'Bolt', bin: 'A', expected: 5),
        CountLine(productId: 'q', name: 'Nut', bin: 'B', expected: 2),
      ],
    );
    expect(count.isComplete, isFalse);
    count = count.setCount('p', 3).setCount('q', 2);
    expect(count.isComplete, isTrue);
    expect(count.accuracy, 0.5);
    expect(varianceValue(count, [product()]), -4);
    final fix = count.corrections(actor: 'A', now: _now, id: () => 'x').single;
    // Four units arrived after the shelf was counted; they must survive.
    expect(fix.applyTo(product(stock: const {'l1': 9}))!.quantity, 7);
  });

  test('abc classes follow outgoing value', () {
    final items = [for (final id in 'abcd'.split('')) product(id: id)];
    final groups = abcAnalysis(items, [
      move(MovementType.stockOut, 85, product: 'a'),
      move(MovementType.stockOut, 11, product: 'b'),
      move(MovementType.stockOut, 4, product: 'c'),
    ], _now);
    expect(groups[AbcClass.a]!.map((p) => p.id), ['a']);
    expect(groups[AbcClass.b]!.map((p) => p.id), ['b']);
    expect(groups[AbcClass.c]!.map((p) => p.id), ['c', 'd']);
    expect(deadStock(items, const [], _now), hasLength(4));
  });

  test('only managers hear about counts to review', () {
    final count = StockCount(
      id: 'c',
      number: 'SC-1',
      locationId: 'l1',
      lines: const [],
      startedAt: _now,
      countedBy: 'A',
      status: CountStatus.review,
    );
    List<NoticeKind> kinds(Role role) => [
      for (final n in notices(
        products: [
          product(),
          product(id: 'q', stock: const {}),
        ],
        orders: [order()],
        counts: [count],
        role: role,
        now: _now,
      ))
        n.kind,
    ];
    expect(kinds(Role.manager), [
      NoticeKind.lateOrder,
      NoticeKind.countReview,
      NoticeKind.outOfStock,
      NoticeKind.lowStock,
    ]);
    expect(kinds(Role.clerk), isNot(contains(NoticeKind.countReview)));
  });

  test('code 39 has thirteen modules plus gaps per character', () {
    final widths = Code39.encode('TOO-1800');
    const characters = 10;
    expect(widths.length, characters * 9 + characters - 1);
    expect(
      widths.reduce((a, b) => a + b),
      characters * (6 + 3 * 3) + characters - 1,
    );
    expect(Code39.canEncode('a*b'), isFalse);
  });

  test('csv lists each location and neutralises formulas', () {
    final csv = stockCsv(
      [product()],
      const [Location(id: 'l1', name: '=Main', kind: LocationKind.shop)],
    );
    expect(csv.split('\n').first, contains("'=Main"));
    expect(csv.split('\n').last, 'B-1,Bolt,Tools,A-1,5,5,2.0000,10.00');
  });
}
