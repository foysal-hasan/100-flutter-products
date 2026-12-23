import 'package:tickerly/app.dart';
import 'package:tickerly/data/mock_seed.dart';
import 'package:tickerly/domain/market.dart';
import 'package:tickerly/domain/order.dart';
import 'package:tickerly/domain/performance.dart';
import 'package:tickerly/domain/portfolio.dart';
import 'package:tickerly/domain/screener.dart';
import 'package:tickerly/domain/watchlist.dart';

import 'support/test_app.dart';

Order order(
  OrderSide side,
  int shares,
  double price,
  int day, {
  OrderType type = OrderType.market,
  OrderStatus status = OrderStatus.filled,
}) => Order(
  id: '$day',
  symbol: 'NVLA',
  side: side,
  type: type,
  status: status,
  shares: shares,
  triggerPrice: type == OrderType.market ? null : price,
  price: status == OrderStatus.filled ? price : null,
  placedAt: DateTime(2026, 1, day),
  closedAt: status == OrderStatus.open ? null : DateTime(2026, 1, day),
);

Stock stock(
  String id,
  List<double> closes, {
  double eps = 2,
  List<Dividend> dividends = const [],
}) => Stock(
  id: id,
  name: id,
  sector: 'Technology',
  about: '',
  sharesOutstanding: 10,
  earningsPerShare: eps,
  dividends: dividends,
  candles: [
    for (final (i, c) in closes.indexed)
      Candle(
        date: DateTime(2026, 1, i + 1),
        open: c,
        high: c,
        low: c,
        close: c,
        volume: 100,
      ),
  ],
);

void main() {
  smokeTest(
    name: 'tickerly',
    seed: mockSeed,
    app: (s) => TickerlyApp(services: s),
  );

  Portfolio replay(List<Order> orders, {List<Stock> stocks = const []}) =>
      Portfolio.replay(orders, startingCash: 25000, stocks: stocks);

  group('portfolio', () {
    test('replays fills in time order into cash and average cost', () {
      final p = replay([
        order(OrderSide.sell, 5, 200, 3),
        order(OrderSide.buy, 10, 100, 1),
        order(OrderSide.buy, 10, 120, 2),
      ]);
      expect(p.cash, 25000 - 1000 - 1200 + 1000);
      expect(p.positions.single.shares, 15);
      expect(p.positions.single.averageCost, 110);
      expect(p.realisedProfit, 450);
      expect(p.trades.single.daysHeld, 2);
    });

    test('open orders reserve cash and shares', () {
      final p = replay([
        order(OrderSide.buy, 10, 100, 1),
        order(
          OrderSide.sell,
          6,
          150,
          2,
          type: OrderType.limit,
          status: OrderStatus.open,
        ),
        order(
          OrderSide.buy,
          100,
          50,
          3,
          type: OrderType.limit,
          status: OrderStatus.open,
        ),
      ]);
      expect(p.buyingPower, 19000);
      String? check(OrderSide side, int shares, double price) =>
          p.check(side: side, symbol: 'NVLA', shares: shares, price: price);
      expect(check(OrderSide.buy, 190, 100), isNull);
      expect(check(OrderSide.buy, 191, 100), contains('190 shares'));
      expect(check(OrderSide.sell, 4, 100), isNull);
      expect(check(OrderSide.sell, 5, 100), contains('Only 4'));
      expect(check(OrderSide.buy, 0, 100), isNotNull);
    });

    test('dividends go to shares held on the ex-date', () {
      final p = replay(
        [order(OrderSide.buy, 10, 100, 2), order(OrderSide.sell, 10, 100, 5)],
        stocks: [
          stock(
            'NVLA',
            [100, 100],
            dividends: [
              Dividend(DateTime(2026, 1, 1), 1),
              Dividend(DateTime(2026, 1, 3), 1.5),
              Dividend(DateTime(2026, 1, 6), 1),
            ],
          ),
        ],
      );
      expect(p.dividendIncome, 15);
      expect(p.cash, 25015);
    });
  });

  group('order triggers', () {
    bool fires(OrderType type, OrderSide side, double price) => order(
      side,
      1,
      100,
      1,
      type: type,
      status: OrderStatus.open,
    ).triggersAt(price);

    test('limits fill at the price or better', () {
      expect(fires(OrderType.limit, OrderSide.buy, 100), isTrue);
      expect(fires(OrderType.limit, OrderSide.buy, 100.01), isFalse);
      expect(fires(OrderType.limit, OrderSide.sell, 101), isTrue);
      expect(fires(OrderType.limit, OrderSide.sell, 99.99), isFalse);
    });

    test('stops fire when the price moves against you', () {
      expect(fires(OrderType.stop, OrderSide.sell, 99), isTrue);
      expect(fires(OrderType.stop, OrderSide.sell, 101), isFalse);
      expect(fires(OrderType.stop, OrderSide.buy, 101), isTrue);
    });
  });

  group('performance', () {
    test('equity curve follows closes after the purchase', () {
      final curve = equityCurve(
        orders: [order(OrderSide.buy, 10, 100, 2)],
        stocks: [
          stock('NVLA', [100, 100, 110]),
        ],
        startingCash: 2000,
        range: ChartRange.week,
      );
      expect(curve, [2000, 2000, 2100]);
    });

    test('drawdown measures the fall from the peak', () {
      expect(maxDrawdown([100, 120, 90, 150]), 0.25);
      expect(maxDrawdown(const []), 0);
    });

    test('win rate counts profitable sells only', () {
      final p = replay([
        order(OrderSide.buy, 10, 100, 1),
        order(OrderSide.sell, 4, 120, 2),
        order(OrderSide.sell, 4, 90, 3),
      ]);
      final stats = TradeStats(p.trades);
      expect(stats.winRate, 0.5);
      expect(stats.averageWin, 80);
      expect(stats.averageLoss, -40);
      expect(stats.best!.profit, 80);
    });
  });

  test('moving average waits for a full window', () {
    expect(movingAverage([1, 2, 3, 4], 2), [null, 1.5, 2.5, 3.5]);
  });

  test('a live price moves the current session only', () {
    final live = stock('A', [100, 100]).at(105);
    expect(live.price, 105);
    expect(live.candles.last.high, 105);
    expect(live.dayChange, closeTo(0.05, 1e-9));
    expect(live.candles.first.close, 100);
  });

  test('screener combines fundamentals and price', () {
    final stocks = [
      stock('CHEAP', [20, 10]),
      stock('LOSS', [20, 10], eps: -1),
      stock('PRICY', [200, 210]),
    ];
    const screener = Screener(
      onlyProfitable: true,
      maxPrice: 50,
      nearLow: true,
    );
    expect(screener.apply(stocks).single.id, 'CHEAP');
    expect(
      const Screener(sort: ScreenerSort.gainers).apply(stocks).first.id,
      'PRICY',
    );
  });

  test('alerts know their direction and fire once', () {
    final alert = PriceAlert.create(
      symbol: 'A',
      target: 110,
      current: 100,
      now: DateTime(2026),
    );
    expect(alert.isHit(109.99), isFalse);
    expect(alert.isHit(110), isTrue);
    expect(alert.triggered(DateTime(2026)).isHit(120), isFalse);
  });

  group('flows', () {
    Future<void> launch(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpTestApp(
        tester,
        name: 'tickerly',
        seed: mockSeed,
        app: (s) => TickerlyApp(services: s),
      );
    }

    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 6));
    }

    testWidgets('buys shares and records the order', (tester) async {
      await launch(tester);
      await tester.open(find.text('Hearth & Co'));
      await tester.open(find.text('Buy'));
      await tester.enterText(find.byKey(const ValueKey('shares')), '7');
      await tester.pump();
      await tester.open(find.text('Buy 7 shares'));
      await tester.open(find.text('Send order'));
      expect(find.text('Bought 7 HRTH'), findsOneWidget);
      await tester.open(find.text('Done'));
      await tester.pageBack();
      await settle(tester);
      await tester.tab(3);
      await tester.tap(find.text('History'));
      await settle(tester);
      expect(find.text('Buy 7 HRTH'), findsOneWidget);
      await close(tester);
    });

    testWidgets('a limit order waits and can be cancelled', (tester) async {
      await launch(tester);
      await tester.open(find.text('Hearth & Co'));
      await tester.open(find.text('Buy'));
      await tester.tap(find.text('Limit'));
      await settle(tester);
      await tester.enterText(find.byKey(const ValueKey('trigger')), '20');
      await tester.open(find.text('Place limit order'));
      await tester.open(find.text('Send order'));
      expect(find.text(r'Waiting for $20.00'), findsOneWidget);
      await tester.open(find.text('Cancel order'));
      expect(find.text('Cancelled'), findsWidgets);
      await close(tester);
    });

    testWidgets('creates a watchlist with a stock', (tester) async {
      await launch(tester);
      await tester.open(find.byTooltip('New watchlist'));
      await tester.enterText(find.byKey(const ValueKey('name')), 'Later');
      await tester.open(find.text('Breezeway Energy'));
      await tester.tap(find.text('Save watchlist'));
      await settle(tester);
      expect(find.text('Edit Later'), findsOneWidget);
      expect(find.text('Breezeway Energy'), findsOneWidget);
      await close(tester);
    });
  });
}
