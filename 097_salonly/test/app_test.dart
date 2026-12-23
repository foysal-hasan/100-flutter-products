import 'package:salonly/app.dart';
import 'package:salonly/data/mappers.dart';
import 'package:salonly/data/mock_seed.dart';
import 'package:salonly/domain/catalogue.dart';
import 'package:salonly/domain/insights.dart';
import 'package:salonly/domain/notices.dart';
import 'package:salonly/domain/rewards.dart';
import 'package:salonly/domain/slots.dart';
import 'package:salonly/domain/visit.dart';

import 'support/test_app.dart';

// A Monday.
final _day = DateTime(2026, 5, 4);

DateTime _at(int hour, [int minute = 0]) => DateTime(2026, 5, 4, hour, minute);

const _artist = Artist(
  id: 't1',
  name: 'T',
  role: '',
  bio: '',
  categories: [Category.hair],
  workdays: [1, 2],
);

Visit _visit({
  String id = 'x',
  VisitStatus status = VisitStatus.booked,
  String artistId = 't1',
  DateTime? start,
  int minutes = 60,
  int cents = 8000,
  int pointsSpent = 0,
  int rewardCents = 0,
  int giftCents = 0,
  int earned = 0,
}) => Visit(
  id: id,
  clientId: meId,
  serviceId: 's1',
  artistId: artistId,
  start: start ?? _at(10),
  lines: [VisitLine('Cut', minutes, cents)],
  status: status,
  pointsSpent: pointsSpent,
  rewardCents: rewardCents,
  giftCode: giftCents > 0 ? 'G' : '',
  giftCents: giftCents,
  pointsEarned: earned,
);

List<DateTime> _slots(
  List<Visit> visits, {
  List<TimeBlock> blocks = const [],
}) => freeSlots(
  artist: _artist,
  day: _day,
  minutes: 60,
  visits: visits,
  blocks: blocks,
  now: DateTime(2026, 5, 3),
);

void main() {
  smokeTest(
    name: 'salonly',
    seed: mockSeed,
    app: (s) => SalonlyApp(services: s),
  );

  group('free times', () {
    test('skip visits, lunch and the end of the shift', () {
      final free = _slots([_visit()]);
      expect(free.first, _at(9));
      expect(free, isNot(contains(_at(9, 30))));
      expect(free, contains(_at(11)));
      expect(free, isNot(contains(_at(12, 30))));
      expect(free, contains(_at(14)));
      expect(free.last, _at(17));
      expect(
        _slots([_visit(status: VisitStatus.cancelled)]),
        contains(_at(10)),
      );
    });

    test('respect days off and blocks', () {
      expect(
        freeSlots(
          artist: _artist,
          day: DateTime(2026, 5, 6),
          minutes: 60,
          visits: const [],
          now: _day,
        ),
        isEmpty,
      );
      final block = TimeBlock(
        id: 'b',
        artistId: 't1',
        start: _at(9),
        end: _at(17),
        reason: '',
      );
      expect(_slots(const [], blocks: [block]), [_at(17)]);
      expect(blockConflicts(block, [_visit()]), hasLength(1));
      expect(blockConflicts(block, [_visit(start: _at(17))]), isEmpty);
    });

    test('any artist picks the one with less work', () {
      const other = Artist(
        id: 't2',
        name: 'O',
        role: '',
        bio: '',
        categories: [Category.hair],
        workdays: [1],
      );
      final slots = anyArtistSlots(
        artists: [_artist, other],
        day: _day,
        minutes: 60,
        visits: [_visit()],
        now: DateTime(2026, 5, 3),
      );
      expect(slots[_at(15)], other);
      expect(slots[_at(10)], other);
    });
  });

  group('changing a visit', () {
    test('is free a day ahead and costs half later', () {
      final v = _visit(cents: 4255);
      DateTime before(int hours) => v.start.subtract(Duration(hours: hours));
      expect(VisitPolicy.cancelFee(v, before(24)), 0);
      expect(VisitPolicy.cancelFee(v, before(23)), 2128);
      expect(VisitPolicy.cancelFee(v, before(23), staff: true), 0);
      expect(VisitPolicy.cancelFee(v, before(0)), isNull);
      expect(VisitPolicy.canMove(v, before(4)), isTrue);
      expect(VisitPolicy.canMove(v, before(3)), isFalse);
      expect(VisitPolicy.canMove(v, before(3), staff: true), isTrue);
    });

    test('no-show needs a quarter of an hour', () {
      final v = _visit();
      expect(VisitPolicy.canMarkNoShow(v, _at(10, 15)), isFalse);
      expect(VisitPolicy.canMarkNoShow(v, _at(10, 16)), isTrue);
    });
  });

  group('credits', () {
    test('points return when the visit does not happen', () {
      final earned = _visit(status: VisitStatus.completed, earned: 300);
      expect(pointsBalance([earned, _visit(pointsSpent: 200)]), 100);
      expect(
        pointsBalance([
          earned,
          _visit(pointsSpent: 200, status: VisitStatus.cancelled),
        ]),
        300,
      );
    });

    test('gift balance follows the visits that used it', () {
      final card = GiftCard(
        id: 'G',
        cents: 5000,
        to: '',
        from: '',
        boughtAt: _day,
      );
      expect(card.balance([_visit(giftCents: 3000)]), 2000);
      expect(
        card.balance([_visit(giftCents: 3000, status: VisitStatus.cancelled)]),
        5000,
      );
    });

    test('a quote applies the reward, then the gift card, never below 0', () {
      final card = GiftCard(
        id: 'G',
        cents: 5000,
        to: '',
        from: '',
        boughtAt: _day,
      );
      final quote = Quote(
        lines: const [VisitLine('Cut', 60, 4250)],
        reward: Reward.small,
        giftCard: card,
        giftBalance: 5000,
      );
      expect(quote.rewardCents, 2000);
      expect(quote.giftCents, 2250);
      expect(quote.total, 0);
    });

    test('tiers raise the points', () {
      expect(tierFor(29999), Tier.petal);
      expect(tierFor(30000), Tier.rose);
      expect(pointsFor(_visit(cents: 8050), Tier.petal), 80);
      expect(pointsFor(_visit(cents: 8050), Tier.gold), 120);
      expect(pointsFor(_visit(rewardCents: 2000), Tier.petal), 60);
    });
  });

  test('insights count finished visits only', () {
    final data = SalonInsights(
      [
        _visit(status: VisitStatus.completed),
        _visit(id: 'y', status: VisitStatus.noShow),
        _visit(id: 'z', start: DateTime(2026, 3)),
      ],
      const [_artist],
      _at(20),
      days: 7,
    );
    expect(data.revenue, 8000);
    expect(data.noShowRate, 0.5);
    expect(data.topServices.single, ('Cut', 1, 8000));
    // Mondays and Tuesdays, eight working hours each.
    expect(data.utilisation(_artist), closeTo(1 / 16, 0.0001));
  });

  test('notices remind, ask for reviews and skip reviewed visits', () {
    List<NoticeKind> kinds(List<Review> reviews) => guestNotices(
      mine: [
        _visit(start: _at(20)),
        _visit(id: 'done', status: VisitStatus.completed),
      ],
      reviews: reviews,
      openSpots: const [],
      serviceName: (_) => '',
      artistName: (_) => 'T',
      reminderHours: 24,
      now: _at(12),
    ).map((n) => n.kind).toList();
    expect(kinds(const []), [NoticeKind.review, NoticeKind.reminder]);
    expect(
      kinds([
        Review(
          id: 'r',
          artistId: 't1',
          clientId: meId,
          visitId: 'done',
          serviceName: '',
          stars: 5,
          text: '',
          at: _day,
        ),
      ]),
      [NoticeKind.reminder],
    );
  });

  test('visits survive a JSON round trip', () {
    final v = _visit(giftCents: 100).logged(_at(9), 'Booked', byStaff: true);
    expect(visitFromJson(visitToJson(v)), v);
  });

  Future<void> start(WidgetTester tester) => pumpTestApp(
    tester,
    name: 'salonly',
    seed: mockSeed,
    app: (s) => SalonlyApp(services: s),
  );

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('books a service', (tester) async {
    await start(tester);
    await tester.open(find.text('Full menu'));
    await tester.open(find.text('Signature Cut').hitTestable());
    await tester.open(find.text('Choose a time'));
    await tester.open(find.byType(ChoiceChip));
    await tester.open(find.textContaining('Continue'));
    await tester.open(find.textContaining('Confirm'));
    expect(find.text('See you soon'), findsOneWidget);
    expect(find.text('Signature Cut'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('cancels a visit and undoes it', (tester) async {
    await start(tester);
    await tester.tap(find.text('Visits'));
    await settle(tester);
    await tester.open(find.text('Glow Facial').hitTestable());
    await tester.open(find.text('Cancel'));
    await tester.open(find.text('Cancel visit'));
    expect(find.text('Cancelled'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Booked'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('the front desk role changes the tabs', (tester) async {
    await start(tester);
    await tester.open(find.byTooltip('Settings'));
    await tester.open(find.text('Front desk'));
    expect(find.text('Guests'), findsOneWidget);
    expect(find.text('Rewards'), findsNothing);
    await finish(tester);
  });
}
