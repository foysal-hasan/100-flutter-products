import 'package:subtrack/app.dart';
import 'package:subtrack/data/mock_seed.dart';
import 'package:subtrack/domain/alerts.dart';
import 'package:subtrack/domain/spending.dart';
import 'package:subtrack/domain/subscription.dart';
import 'package:subtrack/domain/wallet.dart';
import 'package:subtrack/presentation/widgets/card_form.dart';

import 'support/test_app.dart';

Subscription _sub(
  BillingCycle cycle, {
  String id = 's',
  double price = 12,
  DateTime? first,
  SubscriptionStatus status = SubscriptionStatus.active,
  List<PriceChange> prices = const [],
  List<String> shared = const [],
  int notice = 0,
  double? yearly,
  bool trial = false,
  String? card,
}) => Subscription(
  id: id,
  name: 'Test',
  category: SubscriptionCategory.video,
  price: price,
  cycle: cycle,
  firstBilled: first ?? DateTime(2026, 1, 31),
  status: status,
  priceChanges: prices,
  sharedWith: shared,
  noticeDays: notice,
  yearlyPrice: yearly,
  hasTrial: trial,
  cardId: card,
);

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'subtrack',
    seed: mockSeed,
    app: (s) => SubTrackApp(services: s),
  );
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  smokeTest(
    name: 'subtrack',
    seed: mockSeed,
    app: (s) => SubTrackApp(services: s),
  );

  test('renewals clamp to the end of short months', () {
    expect(
      _sub(BillingCycle.monthly).nextRenewal(DateTime(2026, 2, 5)),
      DateTime(2026, 2, 28),
    );
    expect(
      _sub(BillingCycle.monthly).nextRenewal(DateTime(2026, 3, 1)),
      DateTime(2026, 3, 31),
    );
    expect(
      _sub(BillingCycle.yearly).nextRenewal(DateTime(2026, 2, 5)),
      DateTime(2027, 1, 31),
    );
    expect(_sub(BillingCycle.quarterly).renewalIn(DateTime(2026, 3)), isNull);
  });

  test('weekly billing can charge five times in a month', () {
    final weekly = _sub(BillingCycle.weekly, first: DateTime(2026, 1, 1));
    expect(chargesIn([weekly], DateTime(2026)).length, 5);
    expect(weekly.yearlyCost, 624);
  });

  test('totals normalise cycles and skip inactive subscriptions', () {
    final items = [
      _sub(BillingCycle.monthly),
      _sub(BillingCycle.yearly),
      _sub(BillingCycle.monthly, status: SubscriptionStatus.paused),
    ];
    expect(monthlyTotal(items), 13);
    expect(categorySplit(items)[SubscriptionCategory.video], 13);
  });

  test('paid so far follows price changes', () {
    final s = _sub(
      BillingCycle.monthly,
      first: DateTime(2026, 1, 10),
      prices: [PriceChange(DateTime(2026, 3, 10), 15)],
    );
    expect(s.paidUntil(DateTime(2026, 4, 9)), 39);
    expect(s.priceOn(DateTime(2026, 3, 9)), 12);
    final rise = priceRises([s], DateTime(2026, 12, 1)).single;
    expect(rise.after - rise.before, 3);
  });

  test('a pause skips charges and ends by itself', () {
    final s = _sub(
      BillingCycle.monthly,
      first: DateTime(2026, 1, 10),
    ).pause(DateTime(2026, 2, 1), until: DateTime(2026, 4, 10));
    expect(s.chargesBetween(DateTime(2026), DateTime(2026, 5, 1)), [
      DateTime(2026, 1, 10),
      DateTime(2026, 4, 10),
    ]);
    expect(s.statusOn(DateTime(2026, 4, 9)), SubscriptionStatus.paused);
    expect(s.statusOn(DateTime(2026, 4, 10)), SubscriptionStatus.active);
  });

  group('cancelling', () {
    final s = _sub(
      BillingCycle.monthly,
      first: DateTime(2026, 1, 20),
      notice: 10,
    );

    test('in time ends with the paid period', () {
      final now = DateTime(2026, 3, 10);
      expect(s.cancellation(now), (
        ends: DateTime(2026, 3, 20),
        billedAgain: false,
      ));
      expect(s.cancelBy(now), DateTime(2026, 3, 10));
      expect(s.cancel(now).nextCharge(now), isNull);
    });

    test('inside the notice period costs one more charge', () {
      final now = DateTime(2026, 3, 11);
      final cancelled = s.cancel(now);
      expect(cancelled.endsOn, DateTime(2026, 4, 20));
      expect(cancelled.nextCharge(now), DateTime(2026, 3, 20));
      expect(cancelled.nextCharge(DateTime(2026, 3, 21)), isNull);
      expect(cancelled.savedSince(DateTime(2026, 5, 20)), 24);
    });

    test('a trial ends without a charge', () {
      final trial = _sub(
        BillingCycle.monthly,
        first: DateTime(2026, 3, 20),
        trial: true,
      );
      final now = DateTime(2026, 3, 10);
      expect(trial.inTrial(now), isTrue);
      expect(trial.inTrial(DateTime(2026, 3, 20)), isFalse);
      expect(trial.cancel(now).nextCharge(now), isNull);
    });
  });

  test('shares always add up to the full price', () {
    final s = _sub(BillingCycle.monthly, price: 10, shared: ['a', 'b']);
    expect(s.shareOf(10), 3.33);
    expect(s.ownPart(10), 3.34);
    final balance = PersonBalance(
      const Person(id: 'a', name: 'A'),
      [s],
      [
        Settlement(
          id: '1',
          personId: 'a',
          amount: 3,
          date: DateTime(2026, 3, 2),
        ),
      ],
      DateTime(2026, 3, 15),
    );
    expect(balance.due, 3.33);
    expect(balance.open, 0.33);
  });

  test('yearly plans are only suggested when cheaper', () {
    expect(_sub(BillingCycle.monthly, yearly: 120).yearlyPlanSaving, 24);
    expect(_sub(BillingCycle.monthly, yearly: 144).yearlyPlanSaving, isNull);
    expect(_sub(BillingCycle.yearly, yearly: 5).yearlyPlanSaving, isNull);
  });

  test('alerts cover trials, notice, cards and the limit', () {
    final now = DateTime(2026, 3, 18);
    final alerts = subscriptionAlerts(
      [
        _sub(
          BillingCycle.monthly,
          id: 'trial',
          first: DateTime(2026, 3, 20),
          trial: true,
        ),
        _sub(
          BillingCycle.monthly,
          id: 'gym',
          first: DateTime(2026, 1, 30),
          notice: 10,
          card: 'k',
        ),
      ],
      [
        PaymentCard(
          id: 'k',
          label: 'Card',
          lastDigits: '1234',
          expires: DateTime(2026, 2),
          color: 0xFF000000,
        ),
      ],
      now,
      monthlyLimit: 20,
    );
    expect(alerts.map((a) => a.kind), [
      AlertKind.trialEnds,
      AlertKind.cardFails,
      AlertKind.overLimit,
      AlertKind.cancelSoon,
    ]);
    expect(alerts.last.date, DateTime(2026, 3, 20));
  });

  test('usage checks drive the review', () {
    final now = DateTime(2026, 3, 1);
    final s = _sub(BillingCycle.monthly);
    UsageCheck check(Usage usage, DateTime date) =>
        UsageCheck(id: '$date', subscriptionId: 's', usage: usage, date: date);
    expect(needsReview([s], const [], now), [s]);
    final checks = [
      check(Usage.rarely, DateTime(2026, 2, 20)),
      check(Usage.often, DateTime(2026, 1, 5)),
    ];
    expect(needsReview([s], checks, now), isEmpty);
    expect(unused([s], checks), [s]);
    expect(needsReview([s], checks, DateTime(2026, 4, 21)), [s]);
  });

  test('card expiry is read as a month', () {
    expect(parseExpiry('02/28'), DateTime(2028, 2));
    expect(parseExpiry('13/28'), isNull);
    expect(parseExpiry('2/28'), isNull);
  });

  testWidgets('pauses a subscription and undoes it', (tester) async {
    await _launch(tester);
    await tester.tab(2);
    await tester.open(find.text('Streamly'));
    await tester.tap(find.text('Pause'));
    await settle(tester);
    await tester.tap(find.text('Pause now'));
    await settle(tester);
    expect(find.text('Resume'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Cancel it'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('adds a service from the catalogue', (tester) async {
    await _launch(tester);
    await tester.tab(2);
    await tester.tap(find.text('Add'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'mindf');
    await settle(tester);
    await tester.tap(find.text('Mindframe AI'));
    await settle(tester);
    await tester.tap(find.text('Save subscription'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'mindf');
    await settle(tester);
    expect(find.text('Mindframe AI'), findsOneWidget);
    expect(find.text('Renews today'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('settles what a person owes', (tester) async {
    await _launch(tester);
    await tester.tap(find.text('to collect from others'));
    await settle(tester);
    await tester.tap(find.text('Leo Barros'));
    await settle(tester);
    await tester.tap(find.textContaining('Received \$'));
    await settle(tester);
    expect(find.textContaining('All settled'), findsOneWidget);
    await _finish(tester);
  });
}
