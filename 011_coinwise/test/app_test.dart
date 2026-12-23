import 'package:coinwise/app.dart';
import 'package:coinwise/data/mock_seed.dart';
import 'package:coinwise/domain/alerts.dart';
import 'package:coinwise/domain/books.dart';
import 'package:coinwise/domain/budget.dart';
import 'package:coinwise/domain/category.dart';
import 'package:coinwise/domain/csv_export.dart';
import 'package:coinwise/domain/entry.dart';
import 'package:coinwise/domain/entry_filter.dart';
import 'package:coinwise/domain/insights.dart';
import 'package:coinwise/domain/ledger.dart';
import 'package:coinwise/domain/period.dart';
import 'package:coinwise/domain/recurring.dart';
import 'package:coinwise/domain/wallet.dart';

import 'support/test_app.dart';

Entry entry(
  String id,
  double amount,
  String category,
  DateTime date, {
  bool income = false,
  String wallet = 'w',
  String note = '',
}) => Entry(
  id: id,
  title: id,
  amount: amount,
  categoryId: category,
  walletId: wallet,
  date: date,
  isIncome: income,
  note: note,
);

RecurringRule rule(
  DateTime anchor, {
  Frequency frequency = Frequency.monthly,
  DateTime? nextDue,
}) => RecurringRule(
  id: 'r',
  title: 'Rent',
  amount: 100,
  categoryId: 'home',
  walletId: 'w',
  frequency: frequency,
  anchor: anchor,
  nextDue: nextDue ?? anchor,
);

void main() {
  smokeTest(
    name: 'coinwise',
    seed: mockSeed,
    app: (s) => CoinwiseApp(services: s),
  );

  final march = Period.containing(DateTime(2026, 3, 10));

  group('period', () {
    test('starting on the 25th spans two calendar months', () {
      final p = Period.containing(DateTime(2026, 1, 10), startDay: 25);
      expect(p.start, DateTime(2025, 12, 25));
      expect(p.contains(DateTime(2026, 1, 24, 23, 59)), isTrue);
      expect(p.contains(DateTime(2026, 1, 25)), isFalse);
    });

    test('counts elapsed and remaining days including today', () {
      expect(march.elapsedDays(DateTime(2026, 3, 1)), 1);
      expect(march.remainingDays(DateTime(2026, 3, 31, 20)), 1);
      expect(march.remainingDays(DateTime(2026, 4, 1)), 0);
    });
  });

  test('ledger totals stay exact in cents', () {
    final ledger = Ledger([
      for (var i = 0; i < 10; i++) entry('$i', 0.1, 'a', DateTime(2026, 3, 2)),
      entry('pay', 100, 'pay', DateTime(2026, 3, 2), income: true),
    ]);
    expect(ledger.expense, 1.0);
    expect(ledger.net, 99.0);
    expect(ledger.savingsRate, 0.99);
  });

  group('budget', () {
    final ledger = Ledger([
      entry('feb', 60, 'food', DateTime(2026, 2, 9)),
      entry('mar', 85, 'food', DateTime(2026, 3, 9)),
    ]);
    BudgetStatus status({required bool rollover, double limit = 100}) =>
        BudgetStatus.of(
          Budget(id: 'b', categoryId: 'food', limit: limit, rollover: rollover),
          ledger,
          march,
          DateTime(2026, 3, 22),
        );

    test('warns at the threshold and spreads the rest over the days', () {
      final s = status(rollover: false);
      expect(s.level, BudgetLevel.warning);
      expect(s.dailyAllowance, 1.5);
    });

    test('carries over what last month left', () {
      final s = status(rollover: true);
      expect(s.available, 140);
      expect(s.level, BudgetLevel.onTrack);
    });

    test('never carries a debt over', () {
      final s = status(rollover: true, limit: 50);
      expect(s.carried, 0);
      expect(s.level, BudgetLevel.over);
      expect(s.dailyAllowance, 0);
    });
  });

  group('recurring', () {
    test('31st falls back to month end and recovers', () {
      final r = rule(DateTime(2026, 1, 31));
      expect(r.nextAfter(DateTime(2026, 1, 31)), DateTime(2026, 2, 28));
      expect(r.nextAfter(DateTime(2026, 2, 28)), DateTime(2026, 3, 31));
    });

    test('lists every missed date, none while paused', () {
      final r = rule(DateTime(2026, 3, 2), frequency: Frequency.weekly);
      final now = DateTime(2026, 3, 16, 9);
      expect(r.dueDates(now), hasLength(3));
      expect(r.copyWith(isPaused: true).dueDates(now), isEmpty);
    });

    test('resuming does not back-post the pause', () {
      final r = rule(DateTime(2026, 1, 5)).copyWith(isPaused: true);
      expect(r.resumed(DateTime(2026, 3, 5)).nextDue, DateTime(2026, 3, 5));
      expect(r.resumed(DateTime(2026, 3, 6)).nextDue, DateTime(2026, 4, 5));
    });
  });

  group('books', () {
    const checking = Wallet(
      id: 'w',
      name: 'Main',
      type: WalletType.checking,
      openingBalance: 100,
    );
    const savings = Wallet(
      id: 's',
      name: 'Savings',
      type: WalletType.savings,
      openingBalance: 0,
    );
    final books = Books(
      wallets: const [checking, savings],
      categories: const [
        Category(id: 'food', name: 'Food', icon: 'tag', color: 0),
      ],
      entries: [entry('a', 30, 'food', DateTime(2026, 3, 5))],
      transfers: [
        Transfer(
          id: 't',
          fromId: 'w',
          toId: 's',
          amount: 40,
          date: DateTime(2026, 3, 6),
        ),
      ],
      rules: [rule(DateTime(2026, 3, 20))],
    );

    test('transfers move balances but not net worth or spending', () {
      expect(books.balance(checking), 30);
      expect(books.balance(savings), 40);
      expect(books.netWorth(), 70);
      expect(books.ledger.expense, 30);
      expect(books.netWorth(asOf: DateTime(2026, 3, 5)), 100);
    });

    test('used accounts and categories are protected', () {
      expect(books.walletInUse('w'), isTrue);
      expect(books.walletInUse('s'), isTrue);
      expect(books.categoryInUse('home'), isTrue);
      expect(books.categoryInUse('other'), isFalse);
    });

    test('bills count until the end of the period only', () {
      expect(books.billsUntil(DateTime(2026, 4)), 100);
      expect(books.billsUntil(DateTime(2026, 3, 20)), 0);
    });

    test('alerts cover overdue bills and low balances', () {
      final kinds = buildAlerts(
        books,
        now: DateTime(2026, 3, 22),
        period: march,
        lowBalance: 35,
      ).map((a) => a.kind);
      expect(kinds, containsAll([AlertKind.billOverdue, AlertKind.lowBalance]));
    });
  });

  test('a purchase three times the usual size raises an alert', () {
    final now = DateTime(2026, 3, 22);
    final books = Books(
      entries: [
        for (var i = 20; i < 60; i += 7)
          entry('usual$i', 20, 'fun', now.subtract(Duration(days: i))),
        entry('big', 120, 'fun', now.subtract(const Duration(days: 1))),
        entry('small', 80, 'fun', now.subtract(const Duration(days: 1))),
      ],
    );
    final alerts = buildAlerts(books, now: now, period: march);
    expect(alerts.single.targetId, 'big');
  });

  test('comparison stops at the same day of the previous month', () {
    final comparison = PeriodComparison(
      Ledger([
        entry('early', 50, 'food', DateTime(2026, 2, 3)),
        entry('late', 500, 'food', DateTime(2026, 2, 25)),
        entry('now', 80, 'food', DateTime(2026, 3, 4)),
      ]),
      march,
      DateTime(2026, 3, 10),
    );
    expect(comparison.delta(income: false), 30);
    expect(comparison.movers(income: false).single.delta, 30);
  });

  test('filter combines text, amount and sort order', () {
    final entries = [
      entry('Cafe', 5, 'food', DateTime(2026, 3, 2)),
      entry('Market', 50, 'food', DateTime(2026, 3, 3), note: 'cafe beans'),
      entry('Rent', 900, 'home', DateTime(2026, 3, 1)),
    ];
    final books = Books(entries: entries);
    const filter = EntryFilter(query: 'cafe', sort: EntrySort.largest);
    expect(filter.apply(entries, books).map((e) => e.id), ['Market', 'Cafe']);
    expect(
      const EntryFilter(maxAmount: 10).apply(entries, books).single.id,
      'Cafe',
    );
  });

  test('csv quotes separators and defuses formulas', () {
    final csv = entriesToCsv([
      entry('=SUM(A1), "x"', 5, 'food', DateTime(2026, 3, 2)),
    ], Books());
    expect(csv, contains('"\'=SUM(A1), ""x"""'));
    expect(csv, contains('2026-03-02'));
    expect(csv, contains('-5.00'));
  });

  group('flows', () {
    Future<void> launch(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpTestApp(
        tester,
        name: 'coinwise',
        seed: mockSeed,
        app: (s) => CoinwiseApp(services: s),
      );
    }

    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 6));
    }

    testWidgets('adds an expense, deletes it and undoes', (tester) async {
      await launch(tester);
      await tester.tap(find.text('Add entry'));
      await settle(tester);
      await tester.enterText(find.byKey(const ValueKey('amount')), '12.50');
      await tester.enterText(find.byKey(const ValueKey('title')), 'Bagels');
      await tester.open(find.text('Save entry'));
      await tester.tab(1);
      expect(find.text('Bagels'), findsOneWidget);

      await tester.tap(find.text('Bagels'));
      await settle(tester);
      expect(find.text(r'-$12.50'), findsOneWidget);
      await tester.tap(find.byTooltip('More'));
      await settle(tester);
      await tester.tap(find.text('Delete'));
      await settle(tester);
      expect(find.text('Bagels'), findsNothing);
      await tester.tap(find.text('Undo'));
      await settle(tester);
      expect(find.text('Bagels'), findsOneWidget);
      await close(tester);
    });

    testWidgets('marking a bill paid records it once', (tester) async {
      await launch(tester);
      await tester.tab(2);
      await tester.tap(find.text('Recurring'));
      await settle(tester);
      expect(find.text('Mark paid'), findsNWidgets(2));
      await tester.open(find.text('Mark paid'));
      expect(find.text('Mark paid'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await settle(tester);
      expect(find.text('Mark paid'), findsNWidgets(2));
      await close(tester);
    });

    testWidgets('clears a filter that matches nothing', (tester) async {
      await launch(tester);
      await tester.tab(1);
      await tester.enterText(find.byType(TextField).first, 'zzz');
      await settle(tester);
      expect(find.text('No matches'), findsOneWidget);
      await tester.tap(find.text('Clear filters'));
      await settle(tester);
      expect(find.text('No matches'), findsNothing);
      await close(tester);
    });
  });
}
