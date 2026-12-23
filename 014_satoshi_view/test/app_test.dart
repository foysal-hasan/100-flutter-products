import 'package:satoshi_view/app.dart';
import 'package:satoshi_view/data/mock_seed.dart';
import 'package:satoshi_view/domain/coin.dart';
import 'package:satoshi_view/domain/csv_import.dart';
import 'package:satoshi_view/domain/currency.dart';
import 'package:satoshi_view/domain/ledger.dart';
import 'package:satoshi_view/domain/plan.dart';
import 'package:satoshi_view/domain/price_alert.dart';
import 'package:satoshi_view/domain/rebalance.dart';
import 'package:satoshi_view/domain/tax_report.dart';
import 'package:satoshi_view/domain/transaction.dart';

import 'support/test_app.dart';

CoinTx tx(
  TxType type,
  double amount,
  double price,
  DateTime date, {
  double fee = 0,
  String wallet = 'w1',
  String? to,
  double networkFee = 0,
}) => CoinTx(
  id: '${type.name}-${date.toIso8601String()}',
  type: type,
  coinId: 'BTC',
  walletId: wallet,
  toWalletId: to,
  amount: amount,
  price: price,
  date: date,
  fee: fee,
  networkFee: networkFee,
);

void main() {
  smokeTest(
    name: 'satoshi_view',
    seed: mockSeed,
    app: (s) => SatoshiViewApp(services: s),
  );

  group('ledger', () {
    final history = [
      tx(TxType.buy, 1, 100, DateTime(2025, 1, 10)),
      tx(TxType.buy, 1, 300, DateTime(2025, 6, 10)),
      tx(TxType.buy, 1, 200, DateTime(2025, 9, 10)),
      tx(TxType.sell, 1.5, 400, DateTime(2026, 2, 10)),
    ];

    test('the cost method decides the gain', () {
      double gain(CostMethod m) =>
          Ledger.replay(history, method: m).realisedGain;
      expect(gain(CostMethod.fifo), 600 - 250);
      expect(gain(CostMethod.lifo), 600 - 350);
      expect(gain(CostMethod.hifo), 600 - 400);
    });

    test('fees raise the cost and lower the proceeds', () {
      final ledger = Ledger.replay([
        tx(TxType.buy, 1, 100, DateTime(2026), fee: 2),
        tx(TxType.sell, 1, 150, DateTime(2026, 2), fee: 3),
      ]);
      expect(ledger.realisedGain, closeTo(45, 1e-9));
      expect(ledger.positions, isEmpty);
    });

    test('transfers keep the cost and lose the network fee', () {
      final ledger = Ledger.replay([
        tx(TxType.buy, 1, 100, DateTime(2026)),
        tx(
          TxType.transfer,
          0.5,
          100,
          DateTime(2026, 2),
          to: 'w2',
          networkFee: 0.01,
        ),
      ]);
      expect(ledger.balance('w1', 'BTC'), 0.5);
      expect(ledger.balance('w2', 'BTC'), closeTo(0.49, 1e-9));
      expect(ledger.amountOf('BTC'), closeTo(0.99, 1e-9));
      expect(ledger.realisedGain, 0);
      expect(ledger.networkFees, closeTo(1, 1e-9));
    });

    test('rejects histories that spend coins too early', () {
      final buy = tx(TxType.buy, 1, 100, DateTime(2026, 3, 1));
      final sell = tx(TxType.sell, 1, 100, DateTime(2026, 2, 1));
      expect(ledgerProblem([buy, sell]), contains('less BTC'));
      expect(ledgerProblem([buy]), isNull);
      expect(
        ledgerProblem([
          buy,
          tx(TxType.sell, 0.5, 100, DateTime(2026, 4), wallet: 'w2'),
        ]),
        isNotNull,
      );
    });
  });

  test('tax report splits by year and holding period', () {
    final ledger = Ledger.replay([
      tx(TxType.buy, 2, 100, DateTime(2025, 2, 1)),
      tx(TxType.sell, 1, 150, DateTime(2026, 1, 31)),
      tx(TxType.spend, 1, 180, DateTime(2026, 2, 1)),
      tx(TxType.reward, 1, 40, DateTime(2026, 5, 1)),
    ]);
    final report = TaxReport(ledger, 2026);
    expect(report.shortTermGain, 50);
    expect(report.longTermGain, 80);
    expect(report.income, 40);
    expect(report.toCsv().split('\r\n'), hasLength(3));
    expect(reportYears(ledger, 2026), [2026]);
  });

  group('savings plan', () {
    SavingsPlan plan(DateTime start, PlanFrequency f) => SavingsPlan(
      id: 'p',
      coinId: 'BTC',
      walletId: 'w1',
      amount: 50,
      frequency: f,
      start: start,
      nextDate: start,
    );

    test('monthly plans survive short months', () {
      final feb = plan(DateTime(2026, 1, 31), PlanFrequency.monthly).advanced();
      expect(feb.nextDate, DateTime(2026, 2, 28));
      expect(feb.advanced().nextDate, DateTime(2026, 3, 31));
    });

    test('resuming skips missed purchases', () {
      final p = plan(
        DateTime(2026, 1, 1),
        PlanFrequency.weekly,
      ).paused(true, DateTime(2026, 1, 1));
      expect(p.isDue(DateTime(2026, 2)), isFalse);
      expect(
        p.paused(false, DateTime(2026, 1, 16)).nextDate,
        DateTime(2026, 1, 22),
      );
    });

    test('backtest buys more coins when they are cheap', () {
      final test = PlanBacktest(
        closes: [for (var i = 0; i < 28; i++) i < 14 ? 100 : 50],
        amount: 100,
        frequency: PlanFrequency.biweekly,
        days: 28,
      );
      expect(test.purchases, 2);
      expect(test.invested, 200);
      expect(test.value, 150);
      expect(test.lumpSumValue, 100);
      expect(test.averagePrice, closeTo(66.67, 0.01));
    });
  });

  test('rebalancing trades only what drifted', () {
    final steps = rebalance(
      values: {'BTC': 700, 'ETH': 280, 'KLP': 20},
      targets: const [
        Target(id: 'BTC', percent: 50),
        Target(id: 'ETH', percent: 30),
        Target(id: 'LYR', percent: 20),
      ],
    );
    final trades = {for (final s in steps) s.coinId: s.trade};
    expect(trades, {'BTC': -200, 'LYR': 200, 'ETH': 0, 'KLP': 0});
    expect(rebalance(values: {}, targets: const []), isEmpty);
  });

  test('alerts fire once and can be armed again', () {
    const alert = PriceAlert(
      id: 'a',
      coinId: 'BTC',
      kind: AlertKind.move,
      target: 5,
    );
    expect(alert.isReached(price: 1, dayChange: -0.05), isTrue);
    expect(alert.isReached(price: 1, dayChange: 0.049), isFalse);
    final fired = alert.fired(DateTime(2026));
    expect(fired.isReached(price: 1, dayChange: 0.2), isFalse);
    expect(fired.enabled(true).isReached(price: 1, dayChange: 0.2), isTrue);
  });

  test('csv import explains every bad row', () {
    final result = parseCsv(
      '$importHeader\n'
      '2026-01-02,buy,btc,0.5,100,1\n'
      '2026-01-02,buy,BTC,0.5,100,1\n'
      '2026-01-03,gift,BTC,1,100\n'
      '2099-01-03,buy,BTC,1,100\n'
      '2026-01-03,buy,XXX,1,100\n'
      '2026-01-03,buy,BTC,-1,100',
      coins: {'BTC'},
      walletId: 'w1',
      now: DateTime(2026, 6),
    );
    expect(result.transactions.single.fee, 1);
    expect(result.errors, hasLength(5));
    expect(result.errors.first, 'Line 3: already recorded');
  });

  test('values follow the display currency', () {
    const euro = MoneyFormat(
      currency: DisplayCurrency.eur,
      bitcoinPrice: 50000,
    );
    const bitcoin = MoneyFormat(
      currency: DisplayCurrency.btc,
      bitcoinPrice: 50000,
    );
    expect(euro.value(108), '€100.00');
    expect(bitcoin.value(25000), '0.50000 BTC');
    expect(convert(2, fromPrice: 100, toPrice: 0), 0);
    expect(formatAmount(1234), '1234');
    expect(formatAmount(0.5), '0.5');
  });

  test('mood stays between fear and greed', () {
    Coin coin(double last) => Coin(
      id: 'A',
      name: 'A',
      color: 0,
      category: '',
      about: '',
      supply: 1,
      maxSupply: null,
      closes: [for (var i = 0; i < 29; i++) 100, last],
    );
    expect(marketMood([coin(300)], (c) => c.lastClose), 100);
    expect(marketMood([coin(10)], (c) => c.lastClose), 0);
    expect(marketMood(const [], (c) => 1), 50);
  });

  group('flows', () {
    Future<void> launch(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpTestApp(
        tester,
        name: 'satoshi_view',
        seed: mockSeed,
        app: (s) => SatoshiViewApp(services: s),
      );
    }

    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 6));
    }

    testWidgets('records a purchase and refuses an impossible sale', (
      tester,
    ) async {
      await launch(tester);
      await tester.tab(1);
      await tester.open(find.text('Averon'));
      await tester.open(find.text('Add purchase'));
      await tester.enterText(find.byKey(const ValueKey('amount')), '3.5');
      await tester.open(find.text('Save transaction'));
      expect(find.text('3.5 AVR'), findsWidgets);
      await tester.open(find.text('Add sale'));
      await tester.enterText(find.byKey(const ValueKey('amount')), '4');
      await tester.open(find.text('Save transaction'));
      expect(find.textContaining('would hold less AVR'), findsOneWidget);
      await close(tester);
    });

    testWidgets('recording a due plan clears the reminder', (tester) async {
      await launch(tester);
      await tester.open(find.text('Record'));
      await tester.open(find.text('Save transaction'));
      expect(find.text('Record'), findsNothing);
      await close(tester);
    });

    testWidgets('imports pasted rows', (tester) async {
      await launch(tester);
      await tester.tab(2);
      await tester.open(find.byTooltip('Import CSV'));
      await tester.enterText(
        find.byKey(const ValueKey('csv')),
        '2026-01-05,buy,TND,10,4.8,0.1',
      );
      await settle(tester);
      await tester.open(find.text('Import 1 transaction'));
      await tester.enterText(find.byType(TextField).first, 'Tundra');
      await settle(tester);
      expect(find.text('Bought TND'), findsOneWidget);
      await close(tester);
    });
  });
}
