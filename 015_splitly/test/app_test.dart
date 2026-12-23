import 'package:splitly/app.dart';
import 'package:splitly/data/mock_seed.dart';
import 'package:splitly/domain/activity.dart';
import 'package:splitly/domain/balances.dart';
import 'package:splitly/domain/export.dart';
import 'package:splitly/domain/group.dart';
import 'package:splitly/domain/group_stats.dart';
import 'package:splitly/domain/money.dart';
import 'package:splitly/domain/people.dart';
import 'package:splitly/domain/reminder.dart';
import 'package:splitly/domain/split.dart';
import 'package:splitly/domain/tab_book.dart';

import 'support/test_app.dart';

Expense expense(
  String id,
  Map<String, int> paidBy,
  Map<String, int> shares, {
  String group = 'g',
  DateTime? date,
}) => Expense(
  id: id,
  groupId: group,
  title: id,
  category: ExpenseCategory.food,
  paidBy: paidBy,
  shares: shares,
  date: date ?? DateTime(2026, 5, 1),
  createdBy: me,
);

Payment payment(String from, String to, int cents, {String group = 'g'}) =>
    Payment(
      id: '$from-$to',
      groupId: group,
      from: from,
      to: to,
      cents: cents,
      date: DateTime(2026, 5, 2),
    );

Group makeGroup({
  String id = 'g',
  bool simplifies = true,
  Currency currency = Currency.usd,
}) => Group(
  id: id,
  name: 'Trip',
  kind: GroupKind.trip,
  color: 0,
  members: const [me, 'ann', 'bo'],
  simplifies: simplifies,
  currency: currency,
);

void main() {
  smokeTest(
    name: 'splitly',
    seed: mockSeed,
    app: (s) => SplitlyApp(services: s),
  );

  group('splitting', () {
    int sum(Map<String, int> shares) => shares.values.fold(0, (s, v) => s + v);

    test('an equal split keeps every cent', () {
      expect(splitEqually(1000, ['a', 'b', 'c']), {
        'a': 334,
        'b': 333,
        'c': 333,
      });
    });

    test('weights never lose a cent and skip zero parts', () {
      final shares = splitByWeights(1001, {'a': 1, 'b': 1, 'c': 1, 'd': 0});
      expect(sum(shares), 1001);
      expect(shares.containsKey('d'), isFalse);
      expect(splitByWeights(100, {'a': 2, 'b': 1}), {'a': 67, 'b': 33});
      expect(splitByWeights(100, const {}), isEmpty);
    });

    test('tax and tip follow the items', () {
      final shares = splitItems(1200, const [
        ReceiptItem(name: 'Steak', cents: 750, sharedBy: ['a']),
        ReceiptItem(name: 'Fries', cents: 250, sharedBy: ['a', 'b']),
      ]);
      expect(shares, {'a': 1050, 'b': 150});
    });

    test('drafts explain what is missing', () {
      String format(int c) => Currency.usd.format(c);
      String? check(SplitMode mode, Map<String, num> values) =>
          SplitDraft(mode: mode, values: values).problem(1000, format);
      expect(check(SplitMode.exact, {'a': 600}), r'$4.00 left to assign');
      expect(check(SplitMode.exact, {'a': 1100}), r'$1.00 too much');
      expect(check(SplitMode.percent, {'a': 60, 'b': 40}), isNull);
      expect(check(SplitMode.percent, {'a': 60}), '40% left to assign');
      expect(check(SplitMode.weights, {'a': 0}), isNotNull);
      expect(check(SplitMode.equal, {'a': 0}), isNotNull);
      expect(
        const SplitDraft(
          mode: SplitMode.items,
          items: [
            ReceiptItem(name: 'x', cents: 1100, sharedBy: ['a']),
          ],
        ).problem(1000, format),
        contains(r'$1.00 more'),
      );
    });
  });

  group('balances', () {
    final dinner = expense(
      'dinner',
      {'ann': 900},
      {me: 300, 'ann': 300, 'bo': 300},
    );
    final taxi = expense('taxi', {me: 600}, {me: 200, 'ann': 200, 'bo': 200});

    test('several payers are credited separately', () {
      final e = expense('x', {me: 700, 'ann': 300}, {me: 500, 'bo': 500});
      expect(balancesOf([e], []), {me: 200, 'ann': 300, 'bo': -500});
    });

    test('combining debts needs fewer payments', () {
      final chain = [
        expense('1', {'ann': 100}, {me: 100}),
        expense('2', {'bo': 100}, {'ann': 100}),
      ];
      expect(directDebts(chain, []), hasLength(2));
      expect(simplify(balancesOf(chain, [])), [const Debt(me, 'bo', 100)]);
    });

    test('direct debts are netted per pair', () {
      final debts = directDebts([dinner, taxi], []);
      expect(debts, contains(const Debt(me, 'ann', 100)));
      expect(debts, contains(const Debt('bo', me, 200)));
      expect(debts, contains(const Debt('bo', 'ann', 300)));
    });

    test('payments clear a debt in both modes', () {
      final e = expense('x', {'ann': 500}, {me: 500});
      final paid = [payment(me, 'ann', 500)];
      expect(simplify(balancesOf([e], paid)), isEmpty);
      expect(directDebts([e], paid), isEmpty);
    });
  });

  group('tab book', () {
    final book = TabBook(
      people: const [
        Person(id: 'ann', name: 'Ann Lee'),
        Person(id: 'bo', name: 'Bo'),
      ],
      groups: [
        makeGroup(),
        makeGroup(id: 'e', currency: Currency.eur),
      ],
      expenses: [
        expense('a', {me: 600}, {me: 300, 'ann': 300}),
        expense('b', {'ann': 1000}, {me: 1000}, group: 'e'),
      ],
    );

    test('currencies are never added up', () {
      expect(book.balanceWith('ann'), {Currency.usd: 300, Currency.eur: -1000});
      expect(book.totals[Currency.usd], (owed: 300, owing: 0));
      expect(book.totals[Currency.eur], (owed: 0, owing: 1000));
    });

    test('members with open money cannot leave', () {
      expect(book.leaveProblem(book.groups.first, 'ann'), contains(r'$3.00'));
      expect(book.leaveProblem(book.groups.first, 'bo'), isNull);
    });

    test('export ends with the balances', () {
      final lines = groupToCsv(book, book.groups.first).split('\r\n');
      expect(lines, hasLength(3));
      expect(lines.last, endsWith('3.00,-3.00,0.00'));
    });

    test('activity shows the impact on the user', () {
      final impacts = {
        for (final a in buildActivity(book)) a.subject: a.impact,
      };
      expect(impacts, {'a': 300, 'b': -1000});
    });
  });

  group('repeating expenses', () {
    RepeatingExpense repeat(DateTime date, RepeatFrequency f) =>
        RepeatingExpense(
          id: 'r',
          template: expense('rent', {me: 100}, {me: 100}),
          frequency: f,
          day: date.day,
          nextDate: date,
        );

    test('the 31st moves to month end and back', () {
      final feb = repeat(
        DateTime(2026, 1, 31),
        RepeatFrequency.monthly,
      ).advanced();
      expect(feb.nextDate, DateTime(2026, 2, 28));
      expect(feb.advanced().nextDate, DateTime(2026, 3, 31));
    });

    test('occurrences have stable ids and resuming skips gaps', () {
      final r = repeat(DateTime(2026, 5, 1), RepeatFrequency.weekly);
      expect(r.occurrence().id, 'r-2026-5-1');
      final now = DateTime(2026, 5, 20);
      expect(r.paused(true, now).isDue(now), isFalse);
      expect(
        r.paused(true, now).paused(false, now).nextDate,
        DateTime(2026, 5, 22),
      );
    });
  });

  test('stats count days inclusively and rank categories', () {
    final stats = GroupStats([
      expense('a', {me: 300}, {me: 300}, date: DateTime(2026, 5, 1, 23)),
      expense('b', {me: 600}, {me: 600}, date: DateTime(2026, 5, 3, 1)),
    ]);
    expect(stats.days, 3);
    expect(stats.perDay, 300);
    expect(stats.largest!.id, 'b');
    expect(stats.monthly(DateTime(2026, 6), count: 2).map((m) => m.$2), [
      900,
      0,
    ]);
  });

  test('reminders wait a day and only mention what is owed', () {
    final now = DateTime(2026, 5, 2, 12);
    expect(canRemind(null, now), isTrue);
    expect(canRemind(now.subtract(const Duration(hours: 23)), now), isFalse);
    expect(canRemind(now.subtract(const Duration(hours: 24)), now), isTrue);
    final text = reminderText(
      name: 'Ann',
      owed: {Currency.usd: 300, Currency.eur: -1000},
      groups: ['Trip'],
      tone: ReminderTone.short,
    );
    expect(text, contains(r'$3.00 from Trip'));
    expect(text, isNot(contains('€')));
  });

  test('amount input is parsed to cents', () {
    expect(parseCents('1,234.5'), 123450);
    expect(parseCents('19.99'), 1999);
    expect(parseCents('-1'), isNull);
    expect(parseCents('abc'), isNull);
  });

  group('flows', () {
    Future<void> launch(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpTestApp(
        tester,
        name: 'splitly',
        seed: mockSeed,
        app: (s) => SplitlyApp(services: s),
      );
    }

    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 6));
    }

    testWidgets('adds an expense, deletes it and undoes', (tester) async {
      await launch(tester);
      await tester.open(find.text('Maple Street flat'));
      await tester.open(find.text('Add expense'));
      await tester.enterText(find.byKey(const ValueKey('amount')), '30');
      await tester.enterText(find.byKey(const ValueKey('title')), 'Lamp');
      await tester.open(find.text('Save expense'));
      expect(find.text('Lamp'), findsOneWidget);
      expect(find.text(r'$20.00'), findsOneWidget);
      await tester.open(find.text('Lamp'));
      await tester.tap(find.byTooltip('Delete expense'));
      await settle(tester);
      expect(find.text('Lamp'), findsNothing);
      await tester.tap(find.text('Undo'));
      await settle(tester);
      expect(find.text('Lamp'), findsOneWidget);
      await close(tester);
    });

    testWidgets('settling a debt records a payment', (tester) async {
      await launch(tester);
      await tester.open(find.text('Lisbon long weekend'));
      await tester.open(find.text('Settle up'));
      await tester.open(find.text('Record payment'));
      expect(find.text('Payment recorded'), findsOneWidget);
      await tester.open(find.text('Done'));
      await tester.tap(find.text('Balances'));
      await settle(tester);
      expect(find.text('Payments to make'), findsOneWidget);
      await close(tester);
    });

    testWidgets('an open group cannot be archived', (tester) async {
      await launch(tester);
      await tester.open(find.text('Lisbon long weekend'));
      await tester.open(find.byTooltip('Edit group'));
      await tester.open(find.text('Archive group'));
      expect(find.textContaining('Settle up before'), findsOneWidget);
      await close(tester);
    });

    testWidgets('a comment appears below the expense', (tester) async {
      await launch(tester);
      await tester.open(find.text('Lisbon long weekend'));
      await tester.open(find.text('Seafood dinner'));
      await tester.enterText(find.byKey(const ValueKey('comment')), 'Great!');
      await tester.tap(find.byTooltip('Send comment'));
      await settle(tester);
      await tester.scrollUntilVisible(
        find.text('Great!'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Great!'), findsOneWidget);
      await close(tester);
    });
  });
}
