import 'package:showtime/app.dart';
import 'package:showtime/data/mappers.dart';
import 'package:showtime/data/mock_seed.dart';
import 'package:showtime/domain/alerts.dart';
import 'package:showtime/domain/box_office.dart';
import 'package:showtime/domain/film_query.dart';
import 'package:showtime/domain/film_year.dart';
import 'package:showtime/domain/payment_card.dart';
import 'package:showtime/presentation/cubits/booking_cubit.dart';

import 'support/test_app.dart';

/// Wednesday evening: no matinee, no Tuesday saver.
final _evening = DateTime(2030, 5, 8, 20);

Movie _movie({String certificate = 'PG', DateTime? release}) => Movie(
  id: 'm',
  title: 'M',
  genre: 'Drama',
  minutes: 120,
  rating: 4,
  ratingCount: 3,
  certificate: certificate,
  synopsis: '',
  color: 0xFF000000,
  scene: 'city',
  director: 'Dee',
  cast: const [CastMember('Ann', 'Lead')],
  releaseDate: release ?? DateTime(2030),
);

Screening _screening({
  DateTime? at,
  ScreenFormat format = ScreenFormat.standard,
}) => Screening(
  id: 'x',
  movieId: 'm',
  cinemaId: 'c',
  screen: 1,
  format: format,
  startsAt: at ?? _evening,
);

Ticket _ticket({
  String id = 't',
  DateTime? at,
  List<String> seats = const ['A5'],
  int earned = 100,
  int spent = 0,
}) => Ticket(
  id: id,
  code: 'ST-1',
  screeningId: 'x',
  movieId: 'm',
  cinemaId: 'c',
  screen: 1,
  format: 'Standard',
  startsAt: at ?? _evening,
  minutes: 120,
  seats: seats,
  fares: const {'Adult': 1},
  snacks: const {},
  totalCents: 1550,
  feeCents: 150,
  pointsEarned: earned,
  pointsSpent: spent,
  cardLabel: 'Card',
  bookedAt: (at ?? _evening).subtract(const Duration(days: 1)),
);

const _popcorn = Snack(
  id: 'p',
  name: 'Popcorn',
  detail: '',
  category: 'Popcorn',
  cents: 750,
);

void main() {
  smokeTest(
    name: 'showtime',
    seed: mockSeed,
    app: (s) => ShowtimeApp(services: s),
  );

  group('pricing', () {
    test('the best offer applies and offers do not stack', () {
      final tuesdayNoon = DateTime(2030, 5, 7, 12);
      expect(Pricing.offerFor(_evening), isNull);
      expect(Pricing.offerFor(DateTime(2030, 5, 8, 15, 59))?.percent, 20);
      expect(Pricing.offerFor(DateTime(2030, 5, 8, 16)), isNull);
      expect(Pricing.fareCents(Fare.adult, _screening(at: tuesdayNoon)), 980);
    });

    test('format surcharge is never discounted', () {
      expect(
        Pricing.fareCents(
          Fare.adult,
          _screening(at: DateTime(2030, 5, 8, 11), format: ScreenFormat.xl),
        ),
        1120 + 450,
      );
    });

    Quote quote({PromoCode? promo, Reward? reward, Tier tier = Tier.member}) =>
        Quote.of(
          screening: _screening(),
          fares: const {Fare.adult: 1, Fare.child: 1},
          premiumSeats: 1,
          snacks: {_popcorn: 1},
          tier: tier,
          promo: promo,
          reward: reward,
        );

    test('quote adds tickets, premium, snacks and fees', () {
      expect(quote().totalCents, 1400 + 900 + 300 + 750 + 300);
      expect(quote(tier: Tier.gold).feeCents, 0);
    });

    test('a reward replaces a promo code', () {
      final promo = PromoCode(
        id: 'X',
        detail: '',
        percent: 10,
        minimumCents: 0,
        expiresAt: DateTime(2040),
      );
      const reward = Reward(
        id: 'r',
        name: '',
        detail: '',
        points: 1,
        kind: RewardKind.ticket,
      );
      expect(quote(promo: promo).discountCents, 335);
      expect(quote(promo: promo, reward: reward).discountCents, 1400);
    });

    test('promo codes explain why they fail', () {
      final promo = PromoCode(
        id: 'X',
        detail: '',
        percent: 10,
        minimumCents: 5000,
        expiresAt: DateTime(2030, 5, 8),
      );
      expect(promo.problem(9000, DateTime(2030, 5, 8)), contains('expired'));
      expect(promo.problem(4999, DateTime(2030, 5, 7)), contains(r'$50.00'));
      expect(promo.problem(5000, DateTime(2030, 5, 7)), isNull);
    });
  });

  group('seating', () {
    test('sold seats free up when a ticket is cancelled', () {
      final free = SeatMap(_screening(), const []);
      final seat = free.best(1, SeatPreference.middle).single;
      final ticket = _ticket(seats: [seat]);
      expect(SeatMap(_screening(), [ticket]).taken, contains(seat));
      expect(
        SeatMap(_screening(), [
          ticket.cancel(DateTime(2030)),
        ]).taken.contains(seat),
        isFalse,
      );
    });

    test('best seats are adjacent and free', () {
      final map = SeatMap(_screening(), const []);
      final seats = sortSeats(map.best(3, SeatPreference.back));
      final numbers = seats.map((s) => int.parse(s.substring(1))).toList();
      expect({for (final s in seats) s[0]}, hasLength(1));
      expect(numbers.last - numbers.first, 2);
      expect(seats.any(map.taken.contains), isFalse);
      expect(map.best(11, SeatPreference.back), isEmpty);
    });

    test('a stranded single seat is reported', () {
      final map = SeatMap(_screening(), [
        _ticket(seats: [for (var c = 4; c <= 10; c++) 'C$c']),
      ]);
      if (map.taken.contains('C1') || map.taken.contains('C2')) return;
      expect(map.strandedBy({'C2'}), isNotNull);
      expect(map.strandedBy(const {}), isNull);
    });

    test('seats sort by number, not text', () {
      expect(sortSeats(['B10', 'B2', 'A9']), ['A9', 'B2', 'B10']);
    });
  });

  group('tickets', () {
    test('refund ends two hours before the film', () {
      final t = _ticket();
      expect(t.refundIfCancelled(DateTime(2030, 5, 8, 18)), 1400);
      expect(t.refundIfCancelled(DateTime(2030, 5, 8, 18, 1)), 0);
      expect(t.cancel(DateTime(2030, 5, 7)).refundCents, 1400);
    });

    test('status moves from upcoming to playing to watched', () {
      final t = _ticket();
      expect(t.isUpcoming(DateTime(2030, 5, 8, 19)), isTrue);
      expect(t.isPlaying(DateTime(2030, 5, 8, 21)), isTrue);
      expect(t.isWatched(DateTime(2030, 5, 8, 22)), isTrue);
    });

    test('overlapping bookings are detected', () {
      final office = BoxOffice(movies: [_movie()], tickets: [_ticket()]);
      final now = DateTime(2030, 5, 8, 9);
      expect(
        office.clashWith(_screening(at: DateTime(2030, 5, 8, 18, 30)), now),
        isNotNull,
      );
      expect(
        office.clashWith(_screening(at: DateTime(2030, 5, 8, 22)), now),
        isNull,
      );
    });
  });

  group('loyalty', () {
    test('cancelling returns earned and spent points', () {
      final kept = _ticket(id: 'a', earned: 900);
      final cancelled = _ticket(
        id: 'b',
        earned: 100,
        spent: 500,
      ).cancel(DateTime(2030));
      expect(Loyalty([kept, cancelled]).balance, 900);
    });

    test('tiers use the last twelve months', () {
      final now = DateTime(2030, 6);
      final old = _ticket(at: DateTime(2028), earned: 9000);
      expect(Loyalty([old]).tier(now), Tier.member);
      expect(
        Loyalty([old, _ticket(id: 'n', earned: 1500)]).tier(now),
        Tier.silver,
      );
      expect(Loyalty.pointsFor(1999, Tier.silver), 237);
    });
  });

  group('reviews', () {
    test('only viewers can review, and their rating counts', () {
      final now = DateTime(2030, 5, 9);
      final office = BoxOffice(
        movies: [_movie()],
        tickets: [_ticket()],
        reviews: [
          Review(
            id: 'r',
            movieId: 'm',
            author: 'Me',
            stars: 5,
            text: '',
            createdAt: now,
            isMine: true,
          ),
        ],
      );
      expect(office.canReview('m', now), isTrue);
      expect(office.canReview('m', DateTime(2030, 5, 8)), isFalse);
      expect(office.ratingOf(_movie()), 4.25);
    });
  });

  test('card rules', () {
    expect(CardRules.number('4242 4242 4242 4242'), isNull);
    expect(CardRules.number('4242 4242 4242 4241'), isNotNull);
    expect(CardRules.number('42'), isNotNull);
    expect(CardRules.expiry('13/30', DateTime(2030)), 'Use MM/YY');
    expect(CardRules.expiry('05/30', DateTime(2030, 5, 31)), isNull);
    expect(CardRules.expiry('05/30', DateTime(2030, 6)), isNotNull);
  });

  test('children are not sold R-rated tickets', () {
    expect(Fare.child.isAllowedFor(_movie(certificate: 'R')), isFalse);
    expect(Fare.child.isAllowedFor(_movie()), isTrue);
  });

  test('changing seats keeps fares in step', () {
    final cubit = BookingCubit(_movie(), _screening(), Tier.member)
      ..selectSeats({'A2', 'A3', 'A4'})
      ..setFare(Fare.adult, 1)
      ..setFare(Fare.child, 2);
    expect(cubit.state.unassigned, 0);
    cubit.selectSeats({'A2'});
    expect(cubit.state.unassigned, 0);
    expect(cubit.state.fares[Fare.child], 1);
  });

  test('film search covers people', () {
    final office = BoxOffice(movies: [_movie()]);
    expect(const FilmQuery(text: 'ann').apply(office), hasLength(1));
    expect(const FilmQuery(savedOnly: true).apply(office), isEmpty);
  });

  test('alerts respect the reminder window and dismissals', () {
    final office = BoxOffice(movies: [_movie()], tickets: [_ticket()]);
    final now = DateTime(2030, 5, 7, 21);
    expect(alertsFor(office, now: now, reminderHours: 3), isEmpty);
    expect(alertsFor(office, now: now, reminderHours: 24), hasLength(1));
    expect(
      alertsFor(office, now: now, reminderHours: 24, dismissed: {'reminder-t'}),
      isEmpty,
    );
  });

  test('yearly recap ignores other years', () {
    final office = BoxOffice(
      movies: [_movie()],
      tickets: [
        _ticket(),
        _ticket(id: 'old', at: DateTime(2029, 12, 31, 20)),
      ],
    );
    final recap = FilmYear(office, 2030, DateTime(2030, 6));
    expect(recap.visits, hasLength(1));
    expect(recap.perMonth[4], 1);
  });

  test('seed tickets point at known films and cinemas', () {
    final office = BoxOffice(
      movies: mockSeed['movies']!.map(MovieMapper.fromJson).toList(),
      cinemas: mockSeed['cinemas']!.map(CinemaMapper.fromJson).toList(),
      tickets: mockSeed['tickets']!.map(TicketMapper.fromJson).toList(),
    );
    for (final t in office.tickets) {
      expect(office.movie(t.movieId), isNotNull);
      expect(office.cinema(t.cinemaId), isNotNull);
    }
    expect(office.upcoming(DateTime.now()), hasLength(1));
  });

  Future<void> launch(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(800, 1800)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await pumpTestApp(
      tester,
      name: 'showtime',
      seed: mockSeed,
      app: (s) => ShowtimeApp(services: s),
    );
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('book two seats with a promo code, then cancel', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Get tickets'));
    await settle(tester);
    // Tomorrow: every showtime is still on sale.
    await tester.tap(
      find.text('${DateTime.now().add(const Duration(days: 1)).day}'),
    );
    await settle(tester);
    await tester.open(
      find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('screening-'),
      ),
    );
    await tester.open(find.byKey(const ValueKey('best_2')));
    await tester.tap(find.textContaining('Continue with'));
    await settle(tester);
    await tester.tap(find.textContaining('Review order'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'summer');
    await tester.tap(find.text('Apply'));
    await settle(tester);
    expect(find.text('This code has expired'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'movie10');
    await tester.tap(find.text('Apply'));
    await settle(tester);
    expect(find.textContaining('MOVIE10'), findsOneWidget);
    await tester.tap(find.textContaining(r'Pay $'));
    await settle(tester);
    expect(find.text('You are going!'), findsOneWidget);
    await tester.open(find.text('Cancel booking'));
    await tester.tap(find.text('Cancel booking').last);
    await settle(tester);
    expect(find.text('Cancelled'), findsOneWidget);
    await close(tester);
  });

  testWidgets('review a watched film', (tester) async {
    await launch(tester);
    await tester.open(find.byTooltip('Inbox'));
    await tester.open(find.textContaining('How was Whisper House'));
    await tester.tap(find.byIcon(Icons.star_outline_rounded).last);
    await tester.pump();
    await tester.open(find.text('Post review'));
    expect(find.textContaining('How was Whisper House'), findsNothing);
    await close(tester);
  });
}
