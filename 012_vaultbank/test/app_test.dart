import 'package:vaultbank/app.dart';
import 'package:vaultbank/data/mock_seed.dart';
import 'package:vaultbank/domain/account.dart';
import 'package:vaultbank/domain/bank.dart';
import 'package:vaultbank/domain/bank_card.dart';
import 'package:vaultbank/domain/notice.dart';
import 'package:vaultbank/domain/payment.dart';
import 'package:vaultbank/domain/schedule.dart';
import 'package:vaultbank/domain/statement.dart';
import 'package:vaultbank/domain/transaction.dart';
import 'package:vaultbank/domain/transaction_filter.dart';

import 'support/test_app.dart';

BankTransaction tx(
  String id,
  double amount,
  DateTime date, {
  String category = 'Food',
  String? cardId,
  String? payeeId,
}) => BankTransaction(
  id: id,
  accountId: 'a',
  title: id,
  category: category,
  amount: amount,
  date: date,
  cardId: cardId,
  payeeId: payeeId,
);

void main() {
  smokeTest(
    name: 'vaultbank',
    seed: mockSeed,
    app: (s) => VaultBankApp(services: s),
  );

  final now = DateTime(2026, 5, 20, 12);
  const account = Account(
    id: 'a',
    name: 'Main',
    number: '12345678',
    balance: 3000,
  );

  group('payment policy', () {
    Payee payee(Duration age) => Payee(
      id: 'p',
      name: 'Mira',
      bank: 'Fjord',
      number: '30118842',
      addedAt: now.subtract(age),
    );
    String? check(
      double? amount, {
      Duration age = const Duration(days: 9),
      double sentToday = 0,
      double dailyLimit = 2500,
    }) => PaymentPolicy.problem(
      from: account,
      amount: amount,
      payee: payee(age),
      now: now,
      sentToday: sentToday,
      dailyLimit: dailyLimit,
    );

    test('needs cover and a positive amount', () {
      expect(check(2500), isNull);
      expect(check(0.001), contains('above zero'));
      expect(check(null), isNotNull);
      expect(check(3000.01, dailyLimit: 9999), contains('Not enough'));
    });

    test('daily limit counts what was already sent', () {
      expect(check(500, sentToday: 2000), isNull);
      expect(check(500.01, sentToday: 2000), contains(r'$500.00'));
      expect(check(1, sentToday: 2500), contains('reached'));
    });

    test('new payees are capped for exactly 24 hours', () {
      expect(check(1000, age: const Duration(hours: 1)), isNull);
      expect(check(1001, age: const Duration(hours: 23)), contains('24 hours'));
      expect(check(1001, age: const Duration(hours: 24)), isNull);
    });

    test('own accounts skip limits but must differ', () {
      String? move(String to) => PaymentPolicy.problem(
        from: account,
        amount: 2900,
        toAccountId: to,
        now: now,
        dailyLimit: 10,
      );
      expect(move('b'), isNull);
      expect(move('a'), contains('different'));
    });

    test('spots a repeated payment within a day', () {
      BankTransaction? find(Duration age) => PaymentPolicy.likelyDuplicate(
        [tx('t', -20, now.subtract(age), payeeId: 'p')],
        payeeId: 'p',
        amount: 20,
        now: now,
      );
      expect(find(const Duration(hours: 2)), isNotNull);
      expect(find(const Duration(hours: 25)), isNull);
    });
  });

  group('scheduled payments', () {
    ScheduledPayment item(DateTime date, PaymentFrequency frequency) =>
        ScheduledPayment(
          id: 's',
          payeeId: 'p',
          accountId: 'a',
          amount: 10,
          frequency: frequency,
          day: date.day,
          nextDate: date,
        );

    test('the 31st moves to month end and back', () {
      var s = item(DateTime(2026, 1, 31), PaymentFrequency.monthly).paid();
      expect(s.nextDate, DateTime(2026, 2, 28));
      s = s.paid();
      expect(s.nextDate, DateTime(2026, 3, 31));
    });

    test('resuming skips missed dates', () {
      final s = item(
        DateTime(2026, 5, 1),
        PaymentFrequency.weekly,
      ).paused(true, now);
      expect(s.isDue(now), isFalse);
      expect(s.paused(false, now).nextDate, DateTime(2026, 5, 22));
    });

    test('a one-off has no following date', () {
      expect(item(now, PaymentFrequency.once).following, isNull);
    });
  });

  test('statement works back from the current balance', () {
    final statement = Statement(
      account: account,
      month: DateTime(2026, 4),
      transactions: [
        tx('may', -100, DateTime(2026, 5, 2)),
        tx('out', -50.25, DateTime(2026, 4, 9)),
        tx('in', 200, DateTime(2026, 4, 3)),
      ],
    );
    expect(statement.closing, 3100);
    expect(statement.opening, 2950.25);
    expect(statement.running, [3150.25, 3100]);
    expect(statement.toCsv().split('\r\n'), hasLength(3));
  });

  group('vaults', () {
    final vault = Vault(
      id: 'v',
      name: 'Trip',
      icon: 'flight',
      saved: 100,
      target: 400,
      deadline: DateTime(2026, 8, 31),
      roundUpsFrom: DateTime(2026, 5, 10),
    );

    test('monthly amount reaches the target in time', () {
      expect(vault.monthlyNeeded(now), 100);
      expect(vault.copyWith(saved: 400).monthlyNeeded(now), isNull);
    });

    test('round-ups cover card purchases since the last sweep', () {
      final bank = Bank(
        transactions: [
          tx('a', -4.2, DateTime(2026, 5, 11), cardId: 'c'),
          tx('b', -7, DateTime(2026, 5, 12), cardId: 'c'),
          tx('c', -1.5, DateTime(2026, 5, 13)),
          tx('d', -9.9, DateTime(2026, 5, 9), cardId: 'c'),
        ],
      );
      expect(bank.roundUpsFor(vault), 0.8);
    });
  });

  group('cards', () {
    final card = BankCard(
      id: 'c',
      label: 'Debit',
      number: '9902000000001234',
      expiry: DateTime(2026, 6, 30),
      accountId: 'a',
      monthlyLimit: 100,
      color: 0,
    );

    test('refunds lower what counts against the limit', () {
      final spent = card.spentIn([
        tx('a', -90, now, cardId: 'c'),
        tx('b', 30, now, cardId: 'c', category: 'Income'),
        tx('c', -90, DateTime(2026, 4, 20), cardId: 'c'),
      ], now);
      expect(spent, 60);
    });

    test('a replacement keeps settings under a new number', () {
      final next = card
          .copyWith(isCancelled: true, isFrozen: true, allowsCash: false)
          .replacement(id: 'n', number: '9902000000009999', now: now);
      expect(next.isCancelled || next.isFrozen, isFalse);
      expect(next.allowsCash, isFalse);
      expect(next.expiry, DateTime(2030, 5, 31));
    });

    test('inbox warns about limit and expiry', () {
      final kinds = buildNotices(
        Bank(
          cards: [card],
          transactions: [tx('a', -85, now, cardId: 'c')],
        ),
        now: now,
      ).map((n) => n.kind);
      expect(
        kinds,
        containsAll([NoticeKind.limitNear, NoticeKind.cardExpiring]),
      );
    });
  });

  test('only recent card purchases can be disputed, once', () {
    final purchase = tx('t', -20, now, cardId: 'c');
    final open = Dispute(
      id: 'd',
      transactionId: 't',
      reason: DisputeReason.notMe,
      openedAt: now,
    );
    expect(Dispute.problemWith(purchase, [], now), isNull);
    expect(Dispute.problemWith(purchase, [open], now), contains('already'));
    expect(Dispute.problemWith(purchase, [open.closed()], now), isNull);
    expect(Dispute.problemWith(tx('u', -20, now), [], now), isNotNull);
    expect(
      Dispute.problemWith(purchase, [], now.add(const Duration(days: 121))),
      contains('120 days'),
    );
  });

  test('filter combines account, amount and order', () {
    final items = [
      tx('small', -5, now),
      tx('big', -500, now.subtract(const Duration(days: 3))),
      tx('old', -900, now.subtract(const Duration(days: 60))),
    ];
    const filter = TransactionFilter(days: 30, sort: TransactionSort.largest);
    expect(filter.apply(items, now).map((t) => t.id), ['big', 'small']);
  });

  group('flows', () {
    Future<void> launch(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpTestApp(
        tester,
        name: 'vaultbank',
        seed: mockSeed,
        app: (s) => VaultBankApp(services: s),
      );
    }

    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 6));
    }

    testWidgets('sends money and updates the balance', (tester) async {
      await launch(tester);
      await tester.open(find.text('Send'));
      await tester.enterText(find.byKey(const ValueKey('amount')), '240.55');
      await tester.open(find.text('Review payment'));
      await tester.open(find.text(r'Send $240.55'));
      expect(find.text(r'$240.55 sent'), findsOneWidget);
      expect(find.text(r'$8,000.00'), findsOneWidget);
      await tester.open(find.text('Done'));
      expect(find.text(r'$8,000.00', skipOffstage: false), findsOneWidget);
      await close(tester);
    });

    testWidgets('refuses a payment above the daily limit', (tester) async {
      await launch(tester);
      await tester.open(find.text('Send'));
      await tester.enterText(find.byKey(const ValueKey('amount')), '2600');
      await tester.open(find.text('Review payment'));
      expect(find.textContaining("left of today's limit"), findsOneWidget);
      await close(tester);
    });

    testWidgets('reporting a card lost issues a replacement', (tester) async {
      await launch(tester);
      await tester.tab(1);
      await tester.open(find.text('Limits, number and security'));
      await tester.open(find.text('Report lost or stolen'));
      await tester.tap(find.text('Cancel card'));
      await settle(tester);
      expect(find.textContaining('Your new one ends in'), findsOneWidget);
      await close(tester);
    });

    testWidgets('collects round-ups into the vault', (tester) async {
      await launch(tester);
      await tester.open(find.text('Kyoto in spring'));
      await tester.open(find.text('Collect'));
      expect(find.text(r'$0.00 in round-ups'), findsOneWidget);
      await close(tester);
    });
  });
}
