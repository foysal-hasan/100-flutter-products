import 'package:propertypro/app.dart';
import 'package:propertypro/data/mappers.dart';
import 'package:propertypro/data/mock_seed.dart';
import 'package:propertypro/domain/finance.dart';
import 'package:propertypro/domain/market.dart';
import 'package:propertypro/domain/notices.dart';
import 'package:propertypro/domain/offer.dart';
import 'package:propertypro/domain/property.dart';
import 'package:propertypro/domain/search.dart';
import 'package:propertypro/domain/viewing.dart';

import 'support/test_app.dart';

// A Monday.
final _now = DateTime(2026, 5, 4, 8);

Property _home({
  String id = 'h',
  int price = 500000,
  int sqft = 1000,
  int beds = 3,
  ListingStatus status = ListingStatus.active,
  DateTime? listed,
}) => Property(
  id: id,
  title: 'Home $id',
  area: 'Old Mill',
  type: PropertyType.house,
  beds: beds,
  baths: 1,
  sqft: sqft,
  year: 2000,
  description: '',
  features: const ['Garden'],
  agentId: 'g1',
  status: status,
  prices: [PricePoint(listed ?? DateTime(2026, 4), price)],
);

Offer _offer({String id = 'o', int amount = 480000, bool mine = true}) => Offer(
  id: id,
  propertyId: 'h',
  amount: amount,
  depositPercent: 20,
  closeDays: 60,
  isMine: mine,
  buyer: mine ? '' : 'B',
  expiresAt: _now.add(Offer.answerTime),
);

void main() {
  smokeTest(
    name: 'propertypro',
    seed: mockSeed,
    app: (s) => PropertyProApp(services: s),
  );

  group('finance', () {
    test('monthly payment follows the annuity formula', () {
      expect(
        monthlyPayment(principal: 200000, annualRate: 6, years: 30),
        closeTo(1199.10, 0.01),
      );
      expect(monthlyPayment(principal: 120000, annualRate: 0, years: 10), 1000);
      expect(monthlyPayment(principal: 0, annualRate: 5, years: 10), 0);
    });

    test('the budget uses the tighter lending limit', () {
      const free = BuyerProfile(income: 10000, debts: 0, savings: 100000);
      final price = maxHomePrice(free);
      final cost = MonthlyCost(
        price: price,
        deposit: 100000,
        rate: free.rate,
        years: free.years,
      );
      expect(cost.total, closeTo(2800, 10));
      expect(maxHomePrice(free.copyWith(debts: 1500)), lessThan(price));
      expect(maxHomePrice(free.copyWith(debts: 3600)), 0);
    });

    test('extra payments shorten the loan and save interest', () {
      List<YearBalance> plan(double extra) => amortisation(
        principal: 300000,
        annualRate: 5,
        years: 30,
        extra: extra,
      );
      double interest(List<YearBalance> p) =>
          p.fold(0, (sum, y) => sum + y.interest);
      expect(plan(0), hasLength(30));
      expect(plan(0).last.balance, closeTo(0, 0.01));
      expect(
        plan(0).fold<double>(0, (s, y) => s + y.principal),
        closeTo(300000, 0.01),
      );
      expect(plan(500).length, lessThan(30));
      expect(interest(plan(500)), lessThan(interest(plan(0))));
    });
  });

  group('search', () {
    test('combines rules and hides drafts and sold homes', () {
      const filter = HomeFilter(minBeds: 3, maxPrice: 600000);
      expect(filter.matches(_home()), isTrue);
      expect(filter.matches(_home(beds: 2)), isFalse);
      expect(filter.matches(_home(price: 600001)), isFalse);
      expect(filter.matches(_home(status: ListingStatus.draft)), isFalse);
      expect(filter.matches(_home(status: ListingStatus.sold)), isFalse);
      expect(const HomeFilter(reducedOnly: true).matches(_home()), isFalse);
      expect(
        const HomeFilter(
          reducedOnly: true,
        ).matches(_home().reprice(450000, 'A', _now)),
        isTrue,
      );
      expect(
        const HomeFilter().matches(_home(price: 9000000)),
        isTrue,
        reason: 'the top of the slider has no limit',
      );
    });

    test('a saved search reports homes listed since the last check', () {
      final search = SavedSearch(
        id: 's',
        name: 'S',
        filter: const HomeFilter(),
        checkedAt: DateTime(2026, 4, 10),
      );
      final homes = [_home(), _home(id: 'n', listed: DateTime(2026, 5))];
      expect(search.newMatches(homes).map((h) => h.id), ['n']);
      expect(search.checked(_now).newMatches(homes), isEmpty);
    });
  });

  test('estimates need three similar homes', () {
    final homes = [
      _home(),
      _home(id: 'a', price: 400000),
      _home(id: 'b', price: 600000),
    ];
    expect(estimateValue(homes.first, homes), isNull);
    final estimate = estimateValue(homes.first, [
      ...homes,
      _home(id: 'c', price: 440000),
      _home(id: 'huge', price: 1, sqft: 9000),
    ])!;
    expect(estimate.low, 418000);
    expect(estimate.high, 462000);
    expect(isBest(homes[1], homes, (h) => h.price, lowest: true), isTrue);
    expect(isBest(homes[1], homes, (h) => h.beds), isFalse);
  });

  group('viewings', () {
    final day = DateTime(2026, 5, 5);
    Viewing at(int hour, {bool mine = true, String agent = 'g1'}) => Viewing(
      id: 'v$hour',
      propertyId: 'x',
      agentId: agent,
      at: DateTime(2026, 5, 5, hour),
      isMine: mine,
    );
    List<int> hours(List<Viewing> v) => viewingTimes(
      day: day,
      agentId: 'g1',
      viewings: v,
      now: _now,
    ).map((t) => t.hour).toList();

    test('leave travel time around my own and skip busy agents', () {
      expect(hours(const []), hasLength(10));
      expect(hours([at(12, agent: 'g2')]), isNot(contains(anyOf(11, 12, 13))));
      expect(hours([at(12, mine: false)]), isNot(contains(12)));
      expect(hours([at(12, mine: false)]), contains(13));
      expect(hours([at(12, mine: false, agent: 'g2')]), hasLength(10));
    });

    test('are not offered on Sundays', () {
      expect(
        viewingTimes(
          day: DateTime(2026, 5, 10),
          agentId: 'g1',
          viewings: const [],
          now: _now,
        ),
        isEmpty,
      );
    });
  });

  group('offers', () {
    test('expire when nobody answers in time', () {
      final offer = _offer();
      expect(offer.isLive(_now.add(const Duration(hours: 72))), isTrue);
      final late = _now.add(const Duration(hours: 73));
      expect(offer.statusAt(late), OfferStatus.expired);
      expect(offerProblem(_home(), [offer], _now), isNotNull);
      expect(offerProblem(_home(), [offer], late), isNull);
      expect(
        offerProblem(_home(status: ListingStatus.underOffer), [], _now),
        'This home is under offer',
      );
    });

    test('accepting a counter uses its price and declines the rest', () {
      final countered = _offer().counterWith(495000, 'Agent', _now);
      final result = acceptOffer(
        countered,
        _home(),
        [countered, _offer(id: 'other', mine: false)],
        'You',
        _now,
      );
      expect(result.offer.amount, 495000);
      expect(result.offer.savedStatus, OfferStatus.accepted);
      expect(result.home.status, ListingStatus.underOffer);
      expect(result.declined.single.savedStatus, OfferStatus.declined);
    });

    test('a revised offer goes back to the seller', () {
      final revised = _offer()
          .counterWith(495000, 'Agent', _now)
          .revise(490000, 'You', _now);
      expect(revised.savedStatus, OfferStatus.sent);
      expect(revised.counter, 0);
      expect(revised.events.last.text, contains(r'$490,000'));
    });
  });

  test('price changes are recorded and notify savers', () {
    final cheaper = _home().reprice(470000, 'Agent', _now);
    expect(cheaper.lastDrop, 30000);
    expect(cheaper.events.single.text, contains('reduced'));
    expect(cheaper.reprice(470000, 'Agent', _now), cheaper);
    final notices = buyerNotices(
      homes: [cheaper],
      saved: [SavedHome(id: 'h', savedAt: DateTime(2026, 4, 2))],
      searches: const [],
      offers: const [],
      viewings: const [],
      now: _now,
    );
    expect(notices.single.kind, NoticeKind.priceDrop);
  });

  test('offers and homes survive a JSON round trip', () {
    final offer = _offer().counterWith(1, 'A', _now);
    expect(offerFromJson(offerToJson(offer)), offer);
    final home = _home().reprice(2, 'A', _now);
    expect(propertyFromJson(propertyToJson(home)), home);
  });

  Future<void> start(WidgetTester tester) => pumpTestApp(
    tester,
    name: 'propertypro',
    seed: mockSeed,
    app: (s) => PropertyProApp(services: s),
  );

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('makes an offer', (tester) async {
    await start(tester);
    await tester.enterText(find.byType(TextField).first, 'Granary');
    await settle(tester);
    await tester.open(find.textContaining('Granary Loft 14').last);
    await tester.open(find.text('Make an offer'));
    await tester.enterText(find.byType(TextFormField).first, '700000');
    await tester.open(find.textContaining('Offer \$700,000'));
    await tester.open(find.text('Send offer'));
    expect(
      find.text('Waiting for seller', skipOffstage: false),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.textContaining('You offered'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.textContaining('You offered'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('accepts a counter-offer', (tester) async {
    await start(tester);
    await tester.tap(find.text('Activity'));
    await settle(tester);
    await tester.open(find.text('Offers'));
    await tester.open(find.text(r'$698,000'));
    await tester.open(find.text(r'Accept $719,000'));
    await tester.open(find.text('Accept'));
    expect(find.text('Accepted', skipOffstage: false), findsWidgets);
    expect(
      find.textContaining('sign the contract', skipOffstage: false),
      findsOneWidget,
    );
    await finish(tester);
  });

  testWidgets('an impossible search can be cleared', (tester) async {
    await start(tester);
    await tester.enterText(find.byType(TextField).first, 'castle');
    await settle(tester);
    expect(find.text('No homes match'), findsOneWidget);
    await tester.open(find.text('Clear filters'));
    expect(find.text('No homes match'), findsNothing);
    await finish(tester);
  });
}
