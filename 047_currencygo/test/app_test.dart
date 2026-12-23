import 'package:currencygo/app.dart';
import 'package:currencygo/data/mock_seed.dart';
import 'package:currencygo/domain/alert.dart';
import 'package:currencygo/domain/calculator.dart';
import 'package:currencygo/domain/currency.dart';
import 'package:currencygo/domain/payment.dart';
import 'package:currencygo/domain/trip.dart';

import 'support/test_app.dart';

const _eur = Currency(
  id: 'EUR',
  name: 'Euro',
  symbol: '€',
  history: [0.8, 0.5],
);
const _jpy = Currency(
  id: 'JPY',
  name: 'Yen',
  symbol: '¥',
  history: [160, 150],
  decimals: 0,
);

Spend _spend(
  double usd,
  DateTime date, {
  String paid = 'card',
  double? local,
}) => Spend(
  id: '$usd$date',
  tripId: 't',
  title: 'Lunch, "big"',
  amount: local ?? usd,
  code: 'JPY',
  usd: usd,
  category: SpendCategory.food,
  date: date,
  paidWith: paid,
);

final _trip = Trip(
  id: 't',
  name: 'T',
  code: 'JPY',
  start: DateTime(2026, 3, 1),
  end: DateTime(2026, 3, 10),
  budgetUsd: 1000,
);

String _type(String keys) =>
    keys.split('').fold('0', (input, key) => pressKey(input, key));

void main() {
  smokeTest(
    name: 'currencygo',
    seed: mockSeed,
    app: (s) => CurrencyGoApp(services: s),
  );

  group('currency', () {
    test('converts through the dollar', () {
      expect(_eur.convert(10, _jpy), 3000);
      expect(_eur.historyAgainst(_jpy), [200, 300]);
    });

    test('formats with the right decimals', () {
      expect(_jpy.format(1234.6), '¥1,235');
      expect(_eur.format(-2.345), '-€2.35');
    });

    test('stats locate today in the range', () {
      final stats = RateStats([1, 3, 2]);
      expect((stats.low, stats.high, stats.average), (1, 3, 2));
      expect(stats.position, 0.5);
      expect(RateStats([]).position, 0.5);
    });

    test('mental rule', () {
      expect(MentalRule.forRate(149.5).text, 'Divide by 150');
      expect(MentalRule.forRate(0.79).text, 'Multiply by 1.25');
      expect(MentalRule.forRate(1).text, 'Treat prices as your own');
      expect(MentalRule.forRate(149.5).error.abs(), lessThan(0.01));
    });
  });

  group('calculator', () {
    test('respects precedence and trailing operators', () {
      expect(evaluate('2+3×4'), 14);
      expect(evaluate('100-30÷3-5'), 85);
      expect(evaluate('12.5×2+'), 25);
      expect(evaluate('5÷0'), isNull);
    });

    test('keypad limits digits and replaces operators', () {
      expect(_type('12.345'), '12.34');
      expect(_type('1234567890'), '123456789');
      expect(_type('5+×2'), '5×2');
      expect(_type('5+.5'), '5+0.5');
      expect(pressKey('7', backspace), '0');
    });
  });

  group('payments', () {
    const free = PaymentOption(id: 'a', name: 'A', kind: PaymentKind.card);
    const card = PaymentOption(
      id: 'b',
      name: 'B',
      kind: PaymentKind.card,
      feePercent: 3,
    );
    const atm = PaymentOption(
      id: 'c',
      name: 'C',
      kind: PaymentKind.atm,
      fixedUsd: 5,
    );

    test('ranks by total cost, which depends on the amount', () {
      List<String> order(double yen) => comparePayments(
        [card, atm, free],
        yen,
        _jpy,
      ).map((q) => q.option.id).toList();
      expect(order(15000), ['a', 'b', 'c']);
      expect(order(150000), ['a', 'c', 'b']);
      expect(card.costOf(100), 103);
      expect(atm.costOf(0), 0);
    });
  });

  test('alerts validate and fire', () {
    final alert = RateAlert(
      id: '1',
      from: 'USD',
      to: 'JPY',
      above: true,
      target: 150,
      created: DateTime(2026),
    );
    expect(alert.isReached(149.9), isFalse);
    expect(alert.isReached(150), isTrue);
    expect(alert.copyWith(paused: true).isReached(151), isFalse);
    expect(alert.distance(120), closeTo(0.25, 1e-9));
    String? check(double? target, {String to = 'JPY', String? ignore}) =>
        RateAlert.validate(
          from: 'USD',
          to: to,
          target: target,
          above: true,
          rate: 149,
          existing: [alert],
          ignoreId: ignore,
        );
    expect(check(148), contains('already'));
    expect(check(150), contains('already watch'));
    expect(check(150, ignore: '1'), isNull);
    expect(check(160, to: 'USD'), isNotNull);
    expect(check(null), isNotNull);
  });

  group('trip', () {
    test('days and status include both ends', () {
      expect(_trip.days, 10);
      expect(_trip.status(DateTime(2026, 2, 28, 23)), TripStatus.upcoming);
      expect(_trip.status(DateTime(2026, 3, 10, 23)), TripStatus.active);
      expect(_trip.daysLeft(DateTime(2026, 3, 10, 23)), 1);
      expect(_trip.status(DateTime(2026, 3, 11)), TripStatus.past);
    });

    test('safe to spend spreads the morning balance over days left', () {
      final now = DateTime(2026, 3, 6, 18);
      final report = TripReport(_trip, [
        _spend(500, DateTime(2026, 3, 2)),
        _spend(40, DateTime(2026, 3, 6, 9)),
      ], now);
      expect(report.safeToday, closeTo(60, 1e-9));
      final over = TripReport(_trip, [_spend(2000, now)], now);
      expect(over.safeToday, 0);
      expect(over.left, -1000);
    });

    test('cash pocket tracks what is left and the real rate', () {
      final pocket = CashPocket.of(
        [
          CashTopUp(
            id: 'c',
            tripId: 't',
            code: 'JPY',
            amount: 15000,
            usd: 110,
            source: 'ATM',
            date: DateTime(2026),
          ),
        ],
        [
          _spend(20, DateTime(2026), paid: cashId, local: 3000),
          _spend(20, DateTime(2026), local: 3000),
        ],
      ).single;
      expect(pocket.left, 12000);
      expect(pocket.effectiveRate, closeTo(136.36, 0.01));
    });

    test('CSV escapes quotes', () {
      final csv = tripCsv(
        TripReport(_trip, [_spend(20, DateTime(2026, 3, 2))], DateTime(2026)),
        (id) => id,
      );
      expect(csv.split('\n').last, startsWith('2026-03-02,"Lunch, ""big"""'));
    });
  });

  Future<void> launch(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await pumpTestApp(
      tester,
      name: 'currencygo',
      seed: mockSeed,
      app: (s) => CurrencyGoApp(services: s),
    );
  }

  testWidgets('keypad updates conversions', (tester) async {
    await launch(tester);
    expect(find.text('€92.00'), findsOneWidget);
    for (final key in ['×', '2']) {
      await tester.tap(find.byKey(ValueKey('key_$key')));
    }
    await settle(tester);
    expect(find.text('€184.00'), findsOneWidget);
  });

  testWidgets('cash spends cannot exceed the cash on hand', (tester) async {
    await launch(tester);
    await tester.tab(2);
    await tester.open(find.text('Japan in winter'));
    await tester.open(find.text('Add spend'));
    await tester.enterText(find.byType(TextField).at(0), '990000');
    await tester.enterText(find.byType(TextField).at(1), 'Souvenir');
    await tester.open(find.text('Cash on hand'));
    await tester.open(find.text('Save spend'));
    expect(find.textContaining('in cash'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), '900');
    await tester.open(find.text('Save spend'));
    await tester.open(find.text('Souvenir'));
    expect(find.text('Edit spend'), findsOneWidget);
  });

  testWidgets('creates an alert and lists it', (tester) async {
    await launch(tester);
    await tester.tab(3);
    await tester.open(find.text('New alert'));
    await tester.open(find.text('Save alert'));
    expect(find.textContaining('1 USD above 0.938'), findsOneWidget);
  });
}
