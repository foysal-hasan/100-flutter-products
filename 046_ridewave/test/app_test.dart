import 'package:ridewave/app.dart';
import 'package:ridewave/data/mock_seed.dart';
import 'package:ridewave/domain/insights.dart';
import 'package:ridewave/domain/place.dart';
import 'package:ridewave/domain/pricing.dart';
import 'package:ridewave/domain/reservation.dart';
import 'package:ridewave/domain/ride.dart';
import 'package:ridewave/domain/support.dart';
import 'package:ridewave/domain/wallet.dart';

import 'support/test_app.dart';

const _far = Place(id: 'x', name: 'Far', address: 'A, 1', x: 0.7, y: 0.26);
final _noon = DateTime(2026, 5, 13, 12);

Ride _ride({
  String id = 'r',
  DateTime? date,
  bool business = false,
  RideStatus status = RideStatus.completed,
}) => Ride(
  id: id,
  pickup: Place.pickup,
  destination: _far,
  type: RideType.wave,
  driverId: 'd1',
  km: 10,
  minutes: 21,
  fare: const Fare(base: 250, distance: 750),
  tip: 200,
  date: date ?? _noon,
  paymentId: 'visa',
  business: business,
  status: status,
);

Promo _promo({int uses = 1, DateTime? expires, bool claimed = true}) => Promo(
  id: 'p',
  code: 'SAVE',
  title: 't',
  percentOff: 20,
  capCents: 500,
  minFareCents: 1000,
  expires: expires ?? DateTime(2027),
  usesLeft: uses,
  claimed: claimed,
);

Reservation _booking(String id, DateTime at) => Reservation(
  id: id,
  pickup: Place.pickup,
  destination: _far,
  type: RideType.wave,
  at: at,
  paymentId: 'visa',
);

Driver _driver(
  String id,
  double rating, {
  bool favourite = false,
  bool blocked = false,
}) => Driver(
  id: id,
  name: id,
  type: RideType.wave,
  vehicle: '',
  colour: '',
  plate: '',
  rating: rating,
  trips: 1,
  since: 2020,
  languages: '',
  about: '',
  favourite: favourite,
  blocked: blocked,
);

void main() {
  smokeTest(
    name: 'ridewave',
    seed: mockSeed,
    app: (s) => RideWaveApp(services: s),
  );

  group('pricing', () {
    test('grows with distance and respects the minimum', () {
      Fare quote(double km) =>
          Fare.quote(type: RideType.wave, km: km, at: _noon);
      expect(quote(10).total, 1350);
      expect(quote(0).total, 400);
      expect(quote(1).total, 400);
    });

    test('rush hour raises base and distance but not stops', () {
      final fare = Fare.quote(
        type: RideType.wave,
        km: 10,
        at: DateTime(2026, 5, 13, 8),
        stops: 2,
      );
      expect(fare.demand, 270);
      expect(fare.total, 1350 + 270 + 250);
    });

    test('demand boundaries', () {
      expect(demandAt(DateTime(2026, 5, 13, 9)), 1);
      expect(demandAt(DateTime(2026, 5, 13, 18, 59)), 1.3);
      expect(demandAt(DateTime(2026, 5, 16, 8)), 1, reason: 'Saturday');
      expect(demandAt(DateTime(2026, 5, 15, 22)), 1.5, reason: 'Friday night');
      expect(demandAt(DateTime(2026, 5, 17, 1)), 1.5, reason: 'Sunday 1am');
      expect(demandAt(DateTime(2026, 5, 18, 1)), 1, reason: 'Monday 1am');
    });

    test('promos respect cap, minimum, uses and expiry', () {
      expect(_promo().discountOn(999), 0);
      expect(_promo().discountOn(1000), 200);
      expect(_promo().discountOn(9000), 500);
      expect(_promo(uses: 0).isActive(_noon), isFalse);
      expect(_promo(expires: _noon).isActive(_noon), isFalse);
      expect(
        Fare.quote(
          type: RideType.wave,
          km: 10,
          at: _noon,
          promo: _promo(uses: 0),
        ).discount,
        0,
      );
    });

    test('codes are redeemed once', () {
      expect(redeem([_promo()], 'save', _noon).error, contains('already'));
      expect(redeem([_promo()], 'nope', _noon).error, contains('not exist'));
      final result = redeem([_promo(claimed: false)], ' save ', _noon);
      expect(result.promo!.claimed, isTrue);
    });
  });

  group('reservations', () {
    test('notice, horizon and spacing', () {
      String? check(DateTime at, {String? ignore}) => Reservation.validate(
        at,
        now: _noon,
        existing: [_booking('a', _noon.add(const Duration(hours: 5)))],
        ignoreId: ignore,
      );
      expect(check(_noon.add(const Duration(minutes: 29))), isNotNull);
      expect(check(_noon.add(const Duration(minutes: 30))), isNull);
      expect(check(_noon.add(const Duration(days: 31))), isNotNull);
      final close = _noon.add(const Duration(hours: 5, minutes: 44));
      expect(check(close), contains('Too close'));
      expect(check(close, ignore: 'a'), isNull);
      expect(check(_noon.add(const Duration(hours: 5, minutes: 45))), isNull);
    });

    test('cancelling is free until an hour before', () {
      final at = _noon.add(const Duration(hours: 1));
      expect(_booking('a', at).cancellationFee(_noon), 0);
      expect(
        _booking(
          'a',
          at,
        ).cancellationFee(_noon.add(const Duration(minutes: 1))),
        500,
      );
    });
  });

  test('matching prefers favourites and never picks blocked drivers', () {
    final drivers = [
      _driver('best', 5, blocked: true),
      _driver('good', 4.9),
      _driver('friend', 4.5, favourite: true),
    ];
    expect(matchDriver(drivers, RideType.wave)!.id, 'friend');
    expect(matchDriver(drivers.take(2), RideType.wave)!.id, 'good');
    expect(matchDriver(drivers.take(1), RideType.wave), isNull);
    expect(matchDriver(drivers, RideType.van), isNull);
  });

  test('card number checksum and expiry month', () {
    expect(CardRules.number('4242 4242 4242 4242'), isNull);
    expect(CardRules.number('4242 4242 4242 4241'), isNotNull);
    expect(CardRules.number('4242'), isNotNull);
    expect(CardRules.expiry('05/26', _noon), isNull);
    expect(CardRules.expiry('04/26', _noon), 'Card has expired');
    expect(CardRules.expiry('13/30', _noon), 'Use MM/YY');
  });

  test('a trip has one open report within 30 days', () {
    final ride = _ride();
    final ticket = Ticket(
      id: 't',
      rideId: 'r',
      topic: TicketTopic.fare,
      messages: [TicketMessage(text: 'x', at: _noon)],
    );
    expect(reportBlocker(ride, const [], _noon), isNull);
    expect(reportBlocker(ride, [ticket], _noon), isNotNull);
    expect(reportBlocker(ride, [ticket.close()], _noon), isNull);
    expect(
      reportBlocker(ride, const [], _noon.add(const Duration(days: 30))),
      isNotNull,
    );
  });

  test('monthly spend ignores other months and includes tips', () {
    final rides = [_ride(), _ride(date: DateTime(2026, 4, 30))];
    expect(monthlySpend(rides, _noon), 1200);
    expect(RideInsights(rides, _noon).monthly(2).map((m) => m.$2), [
      1200,
      1200,
    ]);
  });

  test('expense CSV quotes commas and totals business trips only', () {
    final csv = expenseCsv([
      _ride(business: true),
      _ride(id: 'b'),
    ], _noon).split('\n');
    expect(csv, hasLength(3));
    expect(
      csv[1],
      '2026-05-13,Current location,Far,Wave,10.0,10.00,2.00,12.00',
    );
    expect(csv.last, 'Total,,,,,,,12.00');
  });

  Future<void> launch(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await pumpTestApp(
      tester,
      name: 'ridewave',
      seed: mockSeed,
      app: (s) => RideWaveApp(services: s),
    );
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('requests a ride, completes and rates it', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Pulse Gym').first);
    await settle(tester);
    await tester.tap(find.textContaining('Request Wave'));
    for (var i = 0; i < 24; i++) {
      await settle(tester);
    }
    await tester.tap(find.text('Submit rating'));
    await settle(tester);
    expect(find.textContaining('Where to,'), findsOneWidget);
    await tester.tab(1);
    expect(find.text('Pulse Gym'), findsAtLeast(2));
    await finish(tester);
  });

  testWidgets('cancels a reservation and restores it with undo', (
    tester,
  ) async {
    await launch(tester);
    await tester.tab(1);
    await tester.open(find.text('Upcoming'));
    await tester.open(find.text('Meridian Airport'));
    await tester.open(find.text('Cancel reservation'));
    await tester.open(find.widgetWithText(FilledButton, 'Cancel ride'));
    expect(find.text('Meridian Airport'), findsNothing);
    await tester.open(find.text('Undo'));
    expect(find.text('Meridian Airport'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('redeems a promo code once', (tester) async {
    await launch(tester);
    await tester.tab(2);
    await tester.open(find.text('Promos'));
    await tester.enterText(find.byType(TextField), 'hellowave');
    await tester.open(find.text('Add'));
    expect(find.text('Half-price ride'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'hellowave');
    await tester.open(find.text('Add'));
    expect(find.text('You already have this code'), findsOneWidget);
    await finish(tester);
  });
}
