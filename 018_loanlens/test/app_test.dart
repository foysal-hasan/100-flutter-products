import 'package:loanlens/app.dart';
import 'package:loanlens/data/mock_seed.dart';
import 'package:loanlens/domain/debt.dart';
import 'package:loanlens/domain/loan.dart';
import 'package:loanlens/domain/planning.dart';
import 'support/test_app.dart';

Debt _debt(
  String id, {
  double balance = 1000,
  double rate = 12,
  double payment = 100,
  DateTime? firstDue,
  List<RateChange> changes = const [],
}) => Debt(
  id: id,
  name: id,
  lender: 'Bank',
  kind: DebtKind.personal,
  openingBalance: balance,
  annualRate: rate,
  payment: payment,
  firstDue: firstDue ?? DateTime(2026, 1, 31),
  rateChanges: changes,
);

DebtPayment _pay(String debt, double amount, DateTime date, {bool x = false}) =>
    DebtPayment(
      id: '$debt$date$x',
      debtId: debt,
      amount: amount,
      date: date,
      isExtra: x,
    );

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'loanlens',
    seed: mockSeed,
    app: (s) => LoanLensApp(services: s),
  );
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  smokeTest(
    name: 'loanlens',
    seed: mockSeed,
    app: (s) => LoanLensApp(services: s),
  );

  const loan = Loan(
    id: '1',
    name: 'Test',
    principal: 100000,
    annualRate: 6,
    months: 360,
  );

  test('instalment matches the standard formula', () {
    expect(loan.emi, closeTo(599.55, 0.01));
    expect(loan.copyWith(annualRate: 0, months: 100).emi, 1000);
  });

  test('schedule repays the full principal', () {
    final rows = amortise(loan);
    expect(rows.length, 360);
    expect(rows.last.balance, 0);
    expect(
      rows.fold<double>(0, (s, r) => s + r.principal),
      closeTo(100000, 0.01),
    );
  });

  test('an interest-free loan that does not divide evenly still ends at 0', () {
    final rows = amortise(
      loan.copyWith(principal: 1000, annualRate: 0, months: 3),
    );
    expect(rows.map((r) => r.payment), [333.33, 333.33, 333.34]);
  });

  test('interest-only months and a final payment shape the schedule', () {
    final special = loan.copyWith(
      months: 60,
      interestOnlyMonths: 12,
      finalPayment: 20000,
    );
    final rows = amortise(special);
    expect(rows[11].balance, 100000);
    expect(rows[0].payment, 500);
    expect(rows[12].payment, special.emi);
    expect(rows.last.payment, closeTo(20000 + special.emi, 1));
    expect(validateTerms(special), isNull);
    expect(validateTerms(special.copyWith(interestOnlyMonths: 60)), isNotNull);
    expect(validateTerms(special.copyWith(finalPayment: 100000)), isNotNull);
  });

  test('extra payments shorten the loan', () {
    final savings = extraPaymentSavings(loan, 200);
    expect(savings.monthsSaved, greaterThan(100));
    expect(savings.interestSaved, greaterThan(40000));
    expect(extraPaymentSavings(loan, 0).monthsSaved, 0);
    final early = extraPaymentSavings(loan, 0, lumps: {12: 5000});
    final late = extraPaymentSavings(loan, 0, lumps: {240: 5000});
    expect(early.interestSaved, greaterThan(late.interestSaved));
  });

  test('the true yearly cost equals the rate without fees', () {
    expect(effectiveRate(loan), closeTo(6, 0.01));
    expect(effectiveRate(loan.copyWith(fee: 2000)), greaterThan(6.1));
  });

  test('amount and term are solved from a payment', () {
    expect(
      principalFor(payment: loan.emi, annualRate: 6, months: 360),
      closeTo(100000, 2),
    );
    expect(monthsFor(principal: 100000, annualRate: 6, payment: loan.emi), 360);
    expect(monthsFor(principal: 100000, annualRate: 6, payment: 500), isNull);
  });

  group('tracked debt', () {
    final now = DateTime(2026, 3, 5);

    test('splits payments into interest and principal', () {
      final view = DebtView(_debt('a'), [
        _pay('a', 100, DateTime(2026, 1, 31)),
        _pay('a', 200, DateTime(2026, 2, 10), x: true),
      ], now);
      expect(view.ledger.first.interest, 10);
      expect(view.ledger.first.principal, 90);
      expect(view.balance, 710);
      expect(view.interestPaid, 10);
    });

    test('extras do not replace an instalment and month ends hold', () {
      final view = DebtView(_debt('a'), [
        _pay('a', 100, DateTime(2026, 1, 31)),
        _pay('a', 50, DateTime(2026, 2, 10), x: true),
      ], now);
      expect(view.nextDue, DateTime(2026, 2, 28));
      expect(view.isOverdue, isTrue);
      expect(view.debt.dueDate(2), DateTime(2026, 3, 31));
    });

    test('rate changes apply from their date', () {
      final view = DebtView(
        _debt('a', changes: [RateChange(DateTime(2026, 2), 24)]),
        [
          _pay('a', 110, DateTime(2026, 1, 31)),
          _pay('a', 100, DateTime(2026, 2, 28)),
        ],
        now,
      );
      expect(view.ledger[0].interest, 10);
      expect(view.ledger[1].interest, 18);
      expect(view.rate, 24);
    });

    test('payments must cover interest and stay within the debt', () {
      final view = DebtView(_debt('a'), const [], now);
      expect(view.validatePayment(1010, isExtra: false), isNull);
      expect(view.validatePayment(1010.01, isExtra: false), isNotNull);
      expect(view.validatePayment(1000.01, isExtra: true), isNotNull);
      expect(view.validatePayment(9.99, isExtra: false), isNotNull);
      final stuck = DebtView(_debt('b', payment: 10), const [], now);
      expect(stuck.monthsLeft, isNull);
    });

    test('the last instalment is smaller', () {
      final dues = upcomingDues([
        DebtView(_debt('a', balance: 150, rate: 0), const [], now),
      ], DateTime(2027));
      expect(dues.map((d) => d.amount), [100, 50]);
    });
  });

  test('strategies differ in order, and extra money beats none', () {
    final now = DateTime(2026);
    final debts = [
      DebtView(
        _debt('big', balance: 5000, rate: 20, payment: 200),
        const [],
        now,
      ),
      DebtView(
        _debt('small', balance: 600, rate: 5, payment: 50),
        const [],
        now,
      ),
    ];
    final none = planPayoff(debts)!;
    final avalanche = planPayoff(
      debts,
      extra: 100,
      strategy: PayoffStrategy.avalanche,
    )!;
    final snowball = planPayoff(
      debts,
      extra: 100,
      strategy: PayoffStrategy.snowball,
    )!;
    expect(snowball.steps.first.debt.id, 'small');
    expect(
      snowball.steps.first.months,
      lessThan(avalanche.steps.firstWhere((s) => s.debt.id == 'small').months),
    );
    expect(avalanche.interest, lessThan(snowball.interest));
    expect(snowball.interest, lessThan(none.interest));
    expect(avalanche.balances.last, 0);
  });

  test('refinancing breaks even once fees are earned back', () {
    final cheaper = Refinance(
      current: loan,
      offer: loan.copyWith(annualRate: 5, fee: 1000),
    );
    expect(cheaper.breakEvenMonth, inInclusiveRange(12, 13));
    expect(cheaper.lifetimeSaving, greaterThan(20000));
    final longer = Refinance(
      current: loan.copyWith(months: 60),
      offer: loan.copyWith(fee: 500),
    );
    expect(longer.monthlySaving, greaterThan(0));
    expect(longer.lifetimeSaving, lessThan(0));
  });

  test('running debts reduce what is affordable', () {
    Affordability at(double debts) => Affordability(
      monthlyIncome: 5000,
      otherDebts: debts,
      savings: 20000,
      annualRate: 0,
      months: 100,
      share: 0.36,
    );
    expect(at(300).payment, 1500);
    expect(at(300).price, 170000);
    expect(at(2000).loan, 0);
  });

  testWidgets('saves a loan and lists it for comparison', (tester) async {
    await _launch(tester);
    await tester.open(find.text('Save to compare'));
    await tester.enterText(
      find.byKey(const ValueKey('loan_name')),
      'Lake cabin',
    );
    await tester.tap(find.text('Save loan'));
    await settle(tester);
    await tester.tab(3);
    expect(find.text('Lake cabin'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('records an extra payment and undoes its removal', (
    tester,
  ) async {
    await _launch(tester);
    await tester.tab(1);
    await tester.open(find.text('Kitebridge Card · 19.9%'));
    await tester.tap(find.text('Pay extra'));
    await settle(tester);
    await tester.enterText(
      find.byKey(const ValueKey('payment_amount')),
      '99999',
    );
    await tester.tap(find.text('Record payment'));
    await settle(tester);
    expect(find.textContaining('clears this loan'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('payment_amount')),
      '123.45',
    );
    await tester.tap(find.text('Record payment'));
    await settle(tester);
    await tester.open(find.text(r'$123.45'));
    await tester.tap(find.byTooltip('Remove payment').first);
    await settle(tester);
    expect(find.text(r'$123.45'), findsNothing);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text(r'$123.45'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('types an exact rate into the calculator', (tester) async {
    await _launch(tester);
    await tester.open(find.text('5.50%'));
    await tester.enterText(find.byKey(const ValueKey('exact_value')), '0');
    await tester.tap(find.text('Use this value'));
    await settle(tester);
    expect(find.text(r'$500.00'), findsOneWidget);
    await _finish(tester);
  });
}
