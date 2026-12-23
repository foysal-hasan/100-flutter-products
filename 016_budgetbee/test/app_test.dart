import 'package:budgetbee/app.dart';
import 'package:budgetbee/data/mock_seed.dart';
import 'package:budgetbee/domain/alerts.dart';
import 'package:budgetbee/domain/bill.dart';
import 'package:budgetbee/domain/budget.dart';
import 'package:budgetbee/domain/envelope.dart';
import 'package:budgetbee/domain/insights.dart';
import 'package:budgetbee/domain/spend.dart';
import 'support/test_app.dart';

Envelope _envelope(
  String id, {
  double limit = 100,
  bool rollover = true,
  EnvelopeGroup group = EnvelopeGroup.essentials,
}) => Envelope(
  id: id,
  name: id.toUpperCase(),
  icon: 'cart',
  color: 0xFF000000,
  limit: limit,
  rollover: rollover,
  group: group,
);

Spend _spend(String envelope, double amount, DateTime date, {String? payee}) =>
    Spend(
      id: '$envelope$amount$date',
      payee: payee ?? 'Shop',
      date: date,
      splits: [SpendPart(envelope, amount)],
    );

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'budgetbee',
    seed: mockSeed,
    app: (s) => BudgetBeeApp(services: s),
  );
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  smokeTest(
    name: 'budgetbee',
    seed: mockSeed,
    app: (s) => BudgetBeeApp(services: s),
  );

  final jan = DateTime(2026);
  final feb = DateTime(2026, 2);

  group('budget book', () {
    BudgetBook book({bool rollover = true, double spent = 60}) => BudgetBook(
      envelopes: [
        _envelope('a', rollover: rollover),
        _envelope('b'),
      ],
      incomes: [Income(id: 'i', source: 'Pay', amount: 500, date: jan)],
      assignments: [
        Assignment(envelopeId: 'a', month: jan, amount: 100),
        Assignment(envelopeId: 'b', month: jan, amount: 50),
      ],
      spends: [_spend('a', spent, DateTime(2026, 1, 31))],
    );

    test('money not in an envelope is ready to assign', () {
      final month = book().month(jan);
      expect(month.of('a')!.available, 40);
      expect(month.readyToAssign, 350);
    });

    test('unspent money rolls over or returns to the pool', () {
      expect(book().month(feb).of('a')!.carried, 40);
      expect(book().month(feb).readyToAssign, 350);
      expect(book(rollover: false).month(feb).of('a')!.carried, 0);
      expect(book(rollover: false).month(feb).readyToAssign, 390);
    });

    test('overspending is taken from the next month pool', () {
      final over = book(spent: 130);
      expect(over.month(jan).of('a')!.health(), EnvelopeHealth.overspent);
      expect(over.month(jan).readyToAssign, 350);
      expect(over.month(feb).of('a')!.available, 0);
      expect(over.month(feb).readyToAssign, 320);
    });

    test('moves shift money without changing the pool', () {
      final moved = BudgetBook(
        envelopes: book().envelopes,
        incomes: book().incomes,
        assignments: book().assignments,
        moves: [
          Move(id: 'm', fromId: 'a', toId: 'b', amount: 30.10, date: jan),
        ],
      ).month(jan);
      expect(moved.of('a')!.available, 69.90);
      expect(moved.of('b')!.available, 80.10);
      expect(moved.readyToAssign, 350);
    });

    test('only envelopes without history can be deleted', () {
      final withSpare = BudgetBook(
        envelopes: [_envelope('a'), _envelope('z')],
        spends: [_spend('a', 5, jan)],
      );
      expect(withSpare.canDelete('a'), isFalse);
      expect(withSpare.canDelete('z'), isTrue);
    });
  });

  test('a move cannot exceed what is available', () {
    final from = EnvelopeStatus(
      envelope: _envelope('a'),
      assigned: 100,
      spent: 40,
    );
    expect(validateMove(from, 'b', 60), isNull);
    expect(validateMove(from, 'b', 60.01), isNotNull);
    expect(validateMove(from, 'a', 10), isNotNull);
    expect(validateMove(from, 'b', 0), isNotNull);
  });

  test('suggestions fund essentials first and stop at the pool', () {
    final book = BudgetBook(
      envelopes: [
        _envelope('fun', group: EnvelopeGroup.lifestyle),
        _envelope('rent', limit: 120),
      ],
      incomes: [Income(id: 'i', source: 'Pay', amount: 150, date: jan)],
    );
    final plan = suggestAssignments(book, jan, AssignStrategy.plan);
    expect(plan, {'rent': 120, 'fun': 30});
  });

  test('covering prefers everyday envelopes over savings', () {
    final budget = MonthBudget(
      month: jan,
      income: 0,
      readyToAssign: 0,
      statuses: [
        EnvelopeStatus(envelope: _envelope('over'), spent: 10),
        EnvelopeStatus(
          envelope: _envelope('trip', group: EnvelopeGroup.savings),
          assigned: 900,
        ),
        EnvelopeStatus(envelope: _envelope('fun'), assigned: 40),
      ],
    );
    expect(suggestDonor(budget, 'over')!.envelope.id, 'fun');
    expect(suggestDonor(budget, 'fun')!.envelope.id, 'trip');
  });

  test('splits must cover the total exactly', () {
    const parts = [SpendPart('a', 10.10), SpendPart('b', 5.20)];
    expect(validateSplits(parts, 15.30), isNull);
    expect(validateSplits(parts, 15.31), contains('still to split'));
    expect(validateSplits(parts, 15), contains('too much'));
    expect(
      validateSplits(const [SpendPart('a', 1), SpendPart('a', 1)], 2),
      'Use each envelope once',
    );
  });

  group('bills', () {
    Bill bill(DateTime due, Cadence cadence) => Bill(
      id: 'b',
      name: 'Power',
      envelopeId: 'a',
      amount: 30,
      cadence: cadence,
      nextDue: due,
      anchorDay: due.day,
    );

    test('month-end bills return to their day after a short month', () {
      final jan31 = bill(DateTime(2026, 1, 31), Cadence.monthly);
      expect(jan31.advanced().nextDue, DateTime(2026, 2, 28));
      expect(jan31.advanced().advanced().nextDue, DateTime(2026, 3, 31));
      final leap = bill(DateTime(2028, 2, 29), Cadence.yearly);
      expect(leap.advanced().nextDue, DateTime(2029, 2, 28));
    });

    test('a shortfall is reported before the bill arrives', () {
      final book = BudgetBook(
        envelopes: [_envelope('a')],
        incomes: [Income(id: 'i', source: 'Pay', amount: 50, date: jan)],
        assignments: [Assignment(envelopeId: 'a', month: jan, amount: 50)],
      );
      final weekly = bill(DateTime(2026, 1, 12), Cadence.weekly);
      final now = DateTime(2026, 1, 10);
      expect(upcomingFor('a', [weekly], now), 90);
      final alerts = budgetAlerts(book.month(jan), [weekly], now);
      expect(alerts.map((a) => a.kind), [
        AlertKind.billDue,
        AlertKind.shortfall,
      ]);
      expect(alerts.last.amount, 40);
    });
  });

  test('search, period and envelope filters combine', () {
    final now = DateTime(2026, 3, 10);
    final spends = [
      _spend('a', 5, now, payee: 'Corner Bakery'),
      _spend('b', 9, now, payee: 'Bakery Two'),
      _spend('a', 7, DateTime(2026, 2, 20), payee: 'Bakery Old'),
    ];
    const filter = SpendFilter(
      query: 'bakery',
      envelopeId: 'a',
      period: SpendPeriod.month,
    );
    expect(filter.activeCount, 2);
    expect(filter.apply(spends, now).single.payee, 'Corner Bakery');
  });

  test('csv escapes commas and quotes', () {
    final csv = spendsToCsv([
      Spend(
        id: '1',
        payee: 'Tea, "Fine"',
        date: jan,
        splits: const [SpendPart('a', 4.5)],
      ),
    ], (_) => 'Fun');
    expect(csv.split('\n').last, '2026-01-01,"Tea, ""Fine""",Fun,4.50,no,');
  });

  test('payees group without case and rank by total', () {
    final stats = payeeStats([
      _spend('a', 5, jan, payee: 'Cafe'),
      _spend('a', 7, feb, payee: 'cafe '),
      _spend('a', 10, jan, payee: 'Shop'),
    ]);
    expect(stats.first.total, 12);
    expect(stats.first.average, 6);
    expect(stats.first.spends.first.date, feb);
  });

  testWidgets('moves money out of an envelope and reverses it', (tester) async {
    await _launch(tester);
    await tester.open(find.text('Rainy day'));
    await tester.tap(find.text('Move out'));
    await settle(tester);
    await tester.tap(find.text('Into'));
    await settle(tester);
    await tester.tap(find.text('Groceries').last);
    await settle(tester);
    await tester.enterText(find.byKey(const ValueKey('move_amount')), '80');
    await tester.tap(find.widgetWithText(FilledButton, 'Move money'));
    await settle(tester);
    expect(find.text(r'$470.00'), findsOneWidget);
    await tester.open(find.byTooltip('Reverse move'));
    expect(find.text('Move reversed'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('logs an expense, deletes it and undoes', (tester) async {
    await _launch(tester);
    await tester.tab(1);
    await tester.tap(find.text('Log spending'));
    await settle(tester);
    await tester.tap(find.text('Save expense'));
    await settle(tester);
    expect(find.text('Required'), findsNWidgets(2));
    await tester.enterText(find.byKey(const ValueKey('spend_amount')), '4.50');
    await tester.enterText(
      find.byKey(const ValueKey('spend_payee')),
      'Test Kiosk',
    );
    await tester.tap(find.text('Envelope'));
    await settle(tester);
    await tester.tap(find.text('Fun').last);
    await settle(tester);
    await tester.tap(find.text('Save expense'));
    await settle(tester);
    await tester.open(find.text('Test Kiosk'));
    await tester.tap(find.byTooltip('Delete expense'));
    await settle(tester);
    expect(find.text('Test Kiosk'), findsNothing);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Test Kiosk'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('paying a bill records it and advances the date', (tester) async {
    await _launch(tester);
    await tester.tab(2);
    await tester.open(find.text('Lumen Internet'));
    expect(find.text('No payments recorded yet.'), findsOneWidget);
    await tester.tap(find.text('Mark as paid'));
    await settle(tester);
    expect(find.text('No payments recorded yet.'), findsNothing);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('No payments recorded yet.'), findsOneWidget);
    await _finish(tester);
  });
}
