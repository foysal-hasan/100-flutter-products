import 'package:flutter_test/flutter_test.dart';
import 'package:skybound/domain/airport.dart';
import 'package:skybound/domain/booking.dart';
import 'package:skybound/domain/draft.dart';
import 'package:skybound/domain/fares.dart';
import 'package:skybound/domain/flight.dart';
import 'package:skybound/domain/miles.dart';
import 'package:skybound/domain/notices.dart';
import 'package:skybound/domain/seats.dart';
import 'package:skybound/domain/status.dart';
import 'package:skybound/domain/traveller.dart';

Flight flight(
  String id, {
  String from = 'DAC',
  String to = 'SIN',
  int departs = 600,
  int duration = 240,
  double price = 300,
  int stops = 0,
}) => Flight(
  id: id,
  airline: 'Meridian',
  number: 'MD 1',
  from: from,
  to: to,
  departs: departs,
  duration: duration,
  stops: stops,
  price: price,
);

const adult = Passenger(
  travellerId: 'me',
  name: 'Ada Berg',
  type: PassengerType.adult,
);

Booking booking({
  FareFamily family = FareFamily.standard,
  DateTime? date,
  DateTime? bookedAt,
  int total = 401,
  int milesUsed = 0,
}) => Booking(
  id: 'ABC234',
  legs: [Leg(flightId: 'a', date: date ?? DateTime(2026, 5, 20))],
  passengers: const [adult],
  cabin: CabinClass.economy,
  family: family,
  total: total,
  bookedAt: bookedAt ?? DateTime.utc(2026, 4),
  milesUsed: milesUsed,
);

void main() {
  group('flights', () {
    test('search filters and sorts', () {
      final all = [
        flight('a'),
        flight('b', duration: 400, price: 100, stops: 1, departs: 300),
        flight('c', to: 'LHR'),
      ];
      List<String> ids(
        FlightSort sort, [
        FlightFilter f = const FlightFilter(),
      ]) => findFlights(
        all,
        from: 'DAC',
        to: 'SIN',
        sort: sort,
        filter: f,
      ).map((f) => f.id).toList();
      expect(ids(FlightSort.cheapest), ['b', 'a']);
      expect(ids(FlightSort.fastest), ['a', 'b']);
      expect(ids(FlightSort.cheapest, const FlightFilter(nonstopOnly: true)), [
        'a',
      ]);
      expect(ids(FlightSort.cheapest, const FlightFilter(departAfter: 301)), [
        'a',
      ]);
    });

    test('arrival uses local time and counts date changes', () {
      final east = flight('a', departs: 1200);
      expect(east.arrives, 1200 + 240 + 120);
      expect(east.dayShift, 1);
      final west = flight(
        'b',
        from: 'NRT',
        to: 'JFK',
        departs: 60,
        duration: 720,
      );
      expect(west.arrives, 60 + 720 - 840);
      expect(west.dayShift, -1);
      expect(
        east.departureAt(DateTime(2026, 5, 20)),
        DateTime.utc(2026, 5, 20, 14),
      );
    });

    test('distance is symmetric and plausible', () {
      final a = Airport.of('LHR').distanceTo(Airport.of('JFK'));
      expect(a, closeTo(5540, 60));
      expect(Airport.of('JFK').distanceTo(Airport.of('LHR')), closeTo(a, 0.01));
    });
  });

  group('fares', () {
    final today = DateTime(2026, 5);

    test('late and weekend travel costs more', () {
      // Averages over flights cancel the daily demand swing.
      double mean(DateTime date) =>
          [
            for (var i = 0; i < 60; i++)
              fareOn(flight('$i'), date, today: today),
          ].reduce((a, b) => a + b) /
          60;
      final midweek = mean(DateTime(2026, 6, 3));
      expect(mean(DateTime(2026, 6, 5)), greaterThan(midweek));
      expect(mean(DateTime(2026, 5, 6)), greaterThan(midweek));
      expect(mean(DateTime(2026, 7, 15)), lessThan(midweek));
    });

    test('cabins and families scale the same fare', () {
      int fare(CabinClass c, FareFamily f) => fareOn(
        flight('a'),
        DateTime(2026, 6, 4),
        today: today,
        cabin: c,
        family: f,
      );
      final base = fare(CabinClass.economy, FareFamily.light);
      expect(
        fare(CabinClass.business, FareFamily.light),
        closeTo(base * 3.4, 3),
      );
      expect(
        fare(CabinClass.economy, FareFamily.flex),
        closeTo(base * 1.35, 2),
      );
    });

    test('fare levels compare with the period', () {
      const month = [100, 110, 200, 210, 300, 310];
      expect(fareLevel(100, month), FareLevel.low);
      expect(fareLevel(205, month), FareLevel.typical);
      expect(fareLevel(310, month), FareLevel.high);
      expect(fareLevel(310, const [310]), FareLevel.typical);
    });

    test('the cheapest fare of an unserved route is unknown', () {
      expect(
        cheapestOn(const [], from: 'DAC', to: 'SIN', date: today, today: today),
        isNull,
      );
    });
  });

  group('seats', () {
    test('surcharges depend on the row and vanish with Flex', () {
      expect(SeatMap.surcharge('12A'), 30);
      expect(SeatMap.surcharge('7C'), 18);
      expect(SeatMap.surcharge('15C'), 0);
      expect(SeatMap.surcharge('12A', family: FareFamily.flex), 0);
    });

    test('exit rows are for adults, business has no middle seats', () {
      expect(SeatMap.allows('12A', PassengerType.child), isFalse);
      expect(SeatMap.allows('14A', PassengerType.child), isTrue);
      expect(SeatMap.seatsOf(CabinClass.business), hasLength(12));
      expect(SeatMap.exists(2, 'B'), isFalse);
    });

    test('suggestions honour the preference and keep groups together', () {
      List<String> suggest(int count, bool Function(String) taken) =>
          SeatMap.suggest(
            cabin: CabinClass.economy,
            count: count,
            preference: SeatPreference.aisle,
            isTaken: taken,
          );
      expect(suggest(1, (_) => false), ['9C']);
      expect(suggest(3, (s) => s == '9B'), ['9C', '9D', '9E']);
      expect(suggest(2, (_) => true), isEmpty);
    });
  });

  group('travellers', () {
    final child = Traveller(
      id: 'c',
      name: 'Ira',
      birthDate: DateTime(2014, 5, 20),
      passport: 'X123456',
      passportExpiry: DateTime(2026, 11, 20),
    );

    test('ticket type follows the age on the day of travel', () {
      expect(child.typeOn(DateTime(2026, 5, 19)), PassengerType.child);
      expect(child.typeOn(DateTime(2026, 5, 20)), PassengerType.adult);
      expect(child.typeOn(DateTime(2016, 5, 19)), PassengerType.infant);
    });

    test('passports need six months after travel', () {
      expect(child.documentProblem(DateTime(2026, 5, 20)), isNull);
      expect(
        child.documentProblem(DateTime(2026, 5, 21)),
        contains('6 months'),
      );
      expect(child.documentProblem(DateTime(2027)), contains('expires before'));
    });
  });

  group('query and draft', () {
    final query = TripQuery(
      from: 'DAC',
      to: 'SIN',
      depart: DateTime(2026, 6, 4),
      back: DateTime(2026, 6, 10),
      adults: 2,
      children: 1,
      infants: 1,
    );

    test('invalid searches explain themselves', () {
      expect(query.problem, isNull);
      expect(query.copyWith(to: 'DAC').problem, isNotNull);
      expect(query.copyWith(infants: 3).problem, isNotNull);
      expect(query.copyWith(adults: 8).problem, isNotNull);
    });

    test('moving the departure past the return keeps the trip valid', () {
      final moved = query.copyWith(depart: DateTime(2026, 6, 20));
      expect(moved.back, DateTime(2026, 6, 20));
      expect(moved.problem, isNull);
    });

    test('children, infants and extras add up over both flights', () {
      final today = DateTime(2026, 5);
      final draft = TripDraft(
        query: query,
        outbound: flight('a'),
        inbound: flight('b', from: 'SIN', to: 'DAC'),
        family: FareFamily.light,
        seats: const [
          ['12A', '12B', '9C'],
          ['7A', '9B', '9C'],
        ],
        bags: 2,
        hasPriority: true,
      );
      int leg(Flight f, DateTime d) {
        final fare = fareOn(f, d, today: today);
        return fare * 2 + (fare * 0.75).round() + (fare * 0.10).round();
      }

      expect(
        draft.faresIn(today),
        leg(draft.outbound!, query.depart) + leg(draft.inbound!, query.back!),
      );
      expect(draft.seatCost, 78);
      expect(draft.bagCost, 160);
      expect(draft.priorityCost, 120);
    });

    test('miles cover at most half, in whole dollars', () {
      final today = DateTime(2026, 5);
      final draft = TripDraft(query: query, outbound: flight('a'));
      final half = draft.subtotal(today) ~/ 2 * 100;
      expect(draft.maxMiles(today, 10000000), half);
      expect(draft.maxMiles(today, 1290), 1200);
      expect(
        draft.copyWith(miles: 1200).total(today),
        draft.subtotal(today) - 12,
      );
    });
  });

  group('booking rules', () {
    final f = flight('a');
    final departure = f.departureAt(DateTime(2026, 5, 20));

    test('check-in opens 36 hours and closes 1 hour before', () {
      CheckInState at(Duration before) =>
          booking().checkIn(0, f, departure.subtract(before));
      expect(at(const Duration(hours: 36, minutes: 1)), CheckInState.early);
      expect(at(const Duration(hours: 36)), CheckInState.open);
      expect(at(const Duration(hours: 1)), CheckInState.open);
      expect(at(const Duration(minutes: 59)), CheckInState.closed);
      final done = booking().withLeg(
        0,
        booking().legs.first.copyWith(isCheckedIn: true),
      );
      expect(done.checkIn(0, f, departure), CheckInState.done);
    });

    test('refunds follow the fare, with a 24-hour grace period', () {
      final later = DateTime.utc(2026, 5, 10);
      expect(booking().refundAt(later, departure), 201);
      expect(booking(family: FareFamily.light).refundAt(later, departure), 0);
      expect(
        booking(family: FareFamily.flex).refundAt(departure, departure),
        0,
      );
      final fresh = booking(
        family: FareFamily.light,
        bookedAt: DateTime.utc(2026, 5, 9, 12),
      );
      expect(fresh.refundAt(later, departure), 401);
      final lastMinute = booking(
        family: FareFamily.light,
        bookedAt: DateTime.utc(2026, 5, 18),
      );
      expect(lastMinute.refundAt(DateTime.utc(2026, 5, 18), departure), 0);
    });

    test('changes add the fee and only positive fare differences', () {
      int? cost(FareFamily family, int newFare) => changeCost(
        family: family,
        passengers: const [adult],
        oldFare: 300,
        newFare: newFare,
      );
      expect(cost(FareFamily.light, 300), isNull);
      expect(cost(FareFamily.standard, 250), 60);
      expect(cost(FareFamily.standard, 340), 100);
      expect(cost(FareFamily.flex, 250), 0);
    });
  });

  test('miles are earned by flying and returned on cancellation', () {
    final f = flight('a');
    final after = DateTime.utc(2026, 6);
    final flown = booking(milesUsed: 500);
    final earned = MilesAccount.earned(
      f,
      CabinClass.economy,
      FareFamily.standard,
    );
    final account = MilesAccount.of([flown], (_) => f, after);
    expect(account.balance, earned - 500);
    expect(account.lifetime, earned);
    expect(account.tier, MilesTier.blue);
    expect(
      MilesAccount.of([flown.copyWith(refund: 0)], (_) => f, after).balance,
      0,
    );
    expect(
      MilesAccount.of([flown], (_) => f, DateTime.utc(2026, 5)).balance,
      -500,
      reason: 'future flights earn nothing yet',
    );
  });

  test('live status moves through its phases', () {
    final f = flight('a');
    final date = DateTime(2026, 5, 20);
    final leaves = FlightStatus.of(f, date, DateTime.utc(2026)).departure;
    FlightPhase at(int minutes) =>
        FlightStatus.of(f, date, leaves.add(Duration(minutes: minutes))).phase;
    expect(at(-60), FlightPhase.scheduled);
    expect(at(-45), FlightPhase.boarding);
    expect(at(-10), FlightPhase.gateClosed);
    expect(at(120), FlightPhase.airborne);
    expect(at(240), FlightPhase.landed);
    expect(
      FlightStatus.of(
        f,
        date,
        leaves.add(const Duration(minutes: 120)),
      ).progress,
      closeTo(0.5, 0.001),
    );
  });

  test('notices cover check-in, passports and fare targets', () {
    final f = flight('a');
    final departure = f.departureAt(DateTime(2026, 5, 20));
    final notices = noticesFor(
      bookings: [booking()],
      flights: [f],
      watches: [
        FareWatch(
          id: 'w',
          from: 'DAC',
          to: 'SIN',
          date: DateTime(2026, 8),
          target: 100000,
          startPrice: 1,
        ),
        FareWatch(
          id: 'old',
          from: 'DAC',
          to: 'SIN',
          date: DateTime(2026),
          target: 100000,
          startPrice: 1,
        ),
      ],
      travellers: [
        Traveller(id: 'me', name: 'Ada Berg', birthDate: DateTime(1990)),
      ],
      now: departure.subtract(const Duration(hours: 30)),
    );
    expect(notices.map((n) => n.kind), [
      NoticeKind.checkIn,
      NoticeKind.fare,
      NoticeKind.passport,
    ]);
  });
}
