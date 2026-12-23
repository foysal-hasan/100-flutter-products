import 'package:flutter_test/flutter_test.dart';
import 'package:railmate/domain/fares.dart';
import 'package:railmate/domain/insights.dart';
import 'package:railmate/domain/journey.dart';
import 'package:railmate/domain/live.dart';
import 'package:railmate/domain/network.dart';
import 'package:railmate/domain/notices.dart';
import 'package:railmate/domain/pass.dart';
import 'package:railmate/domain/seats.dart';
import 'package:railmate/domain/ticket.dart';

Train train(
  String id,
  List<(String, int)> stops, {
  bool weekdaysOnly = false,
}) => Train(
  id: id,
  name: id,
  lineId: 'l',
  weekdaysOnly: weekdaysOnly,
  stops: [for (final (s, m) in stops) Stop(s, m)],
);

/// Finds a day in 2026 on which [t] runs with the wanted delay.
DateTime dayWithDelay(Train t, bool Function(int delay) wanted) {
  for (var d = 0; d < 365; d++) {
    final date = DateTime(2026, 1, 1 + d);
    if (wanted(LiveTrain.delayOf(t, date))) return date;
  }
  throw StateError('no such day');
}

RailTicket ticket(
  List<TicketLeg> legs, {
  DateTime? date,
  FareType type = FareType.anytime,
  int cents = 4000,
}) => RailTicket(
  id: 'T',
  legs: legs,
  date: date ?? DateTime(2026, 5, 20),
  type: type,
  coach: CoachClass.standard,
  cents: cents,
  boughtAt: DateTime(2026, 5),
);

void main() {
  final monday = DateTime(2026, 5, 18);
  final saturday = DateTime(2026, 5, 23);

  group('planner', () {
    final trains = [
      train('slow', [('a', 480), ('b', 520), ('c', 640)]),
      train('late', [('a', 540), ('b', 580), ('c', 700)]),
      train('link', [('b', 530), ('c', 570)]),
      train('back', [('c', 500), ('a', 600)]),
    ];

    List<Journey> plan({int after = 0, int transfer = 7, int changes = 2}) =>
        planJourneys(
          trains,
          from: 'a',
          to: 'c',
          date: monday,
          after: after,
          minTransfer: transfer,
          maxChanges: changes,
        );

    test('changes trains when that arrives earlier', () {
      final first = plan().first;
      expect(first.legs.map((l) => l.train.id), ['slow', 'link']);
      expect(first.arrives, 570);
      expect(first.transferAfter(0), 10);
    });

    test('respects the time needed to change and the change limit', () {
      expect(plan(transfer: 11).first.changes, 0);
      expect(plan(changes: 0).first.arrives, 640);
      expect(plan(transfer: 10).first.changes, 1);
    });

    test('starts after the wanted time and knows the direction', () {
      expect(plan(after: 481).single.departs, 540);
      expect(plan(after: 541), isEmpty);
      expect(trains.last.serves('a', 'c'), isFalse);
      expect(planJourneys(trains, from: 'a', to: 'a', date: monday), isEmpty);
    });

    test('drops journeys that leave earlier but arrive later', () {
      final all = planJourneys(
        [
          train('early', [('a', 400), ('c', 700)]),
          train('better', [('a', 450), ('c', 600)]),
        ],
        from: 'a',
        to: 'c',
        date: monday,
      );
      expect(all.map((j) => j.legs.first.train.id), ['better']);
    });

    test('weekday trains stay in on Saturday', () {
      final t = [
        train('w', [('a', 1), ('c', 9)], weekdaysOnly: true),
      ];
      expect(planJourneys(t, from: 'a', to: 'c', date: monday), hasLength(1));
      expect(planJourneys(t, from: 'a', to: 'c', date: saturday), isEmpty);
    });

    test('sorting and filtering keep departure as tie-break', () {
      final all = plan();
      expect(arrangeJourneys(all, directOnly: true).single.departs, 540);
      expect(
        arrangeJourneys(all, sort: JourneySort.fewestChanges).first.changes,
        0,
      );
    });
  });

  group('fares', () {
    final journey = Journey([
      JourneyLeg(
        train: train('t', [('a', 570), ('b', 620)]),
        from: 'a',
        to: 'b',
      ),
    ]);

    test('distance, class, party and railcards set the price', () {
      int fare({
        FareType type = FareType.offPeak,
        CoachClass coach = CoachClass.standard,
        int adults = 1,
        int children = 0,
        Railcard card = Railcard.none,
      }) => fareCents(
        km: 100,
        type: type,
        coach: coach,
        adults: adults,
        children: children,
        card: card,
      );
      expect(fare(), 2120);
      expect(fare(adults: 2), 4240);
      expect(fare(children: 1), 2120 + 1060);
      expect(fare(type: FareType.advance), lessThan(fare()));
      expect(fare(coach: CoachClass.first), 3600);
      expect(fare(card: Railcard.youth), 1400);
      expect(fare(card: Railcard.duo), fare());
      expect(fare(adults: 2, card: Railcard.duo), 2800);
    });

    test('peak hours are weekday mornings and evenings', () {
      expect(isPeak(monday, 389), isFalse);
      expect(isPeak(monday, 390), isTrue);
      expect(isPeak(monday, 570), isFalse);
      expect(isPeak(saturday, 480), isFalse);
    });

    test('advance closes the day before, off-peak skips rush hour', () {
      final now = DateTime(2026, 5, 17, 23);
      String? problem(FareType t, DateTime date) =>
          fareProblem(t, journey, date, now);
      expect(problem(FareType.advance, monday), isNull);
      expect(problem(FareType.advance, now), isNotNull);
      expect(problem(FareType.offPeak, monday), isNull);
      expect(problem(FareType.anytime, now), isNull);
    });
  });

  group('delays', () {
    final t = train('RM1', [('a', 600), ('b', 660)]);
    final leg = JourneyLeg(train: t, from: 'a', to: 'b');

    test('compensation steps', () {
      expect([14, 15, 29, 30, 59, 60].map(compensationShare), [
        0,
        0.25,
        0.25,
        0.5,
        0.5,
        1,
      ]);
    });

    test('the position follows the clock and the delay', () {
      final date = dayWithDelay(t, (d) => d == 17);
      LiveTrain at(int minute) => LiveTrain.of(
        t,
        date,
        DateTime(date.year, date.month, date.day, 0, minute),
      );
      expect(at(610).isRunning, isFalse);
      expect(at(647).position, closeTo(0.5, 0.001));
      expect(at(677).hasFinished, isTrue);
    });

    test('a missed connection waits for the next train', () {
      final first = train('F', [('a', 600), ('b', 640)]);
      final next = train('N', [('b', 650), ('c', 700)]);
      final later = train('L', [('b', 720), ('c', 770)]);
      final journey = Journey([
        JourneyLeg(train: first, from: 'a', to: 'b'),
        JourneyLeg(train: next, from: 'b', to: 'c'),
      ]);
      var date = DateTime(2026);
      while (LiveTrain.delayOf(first, date) < 17 ||
          LiveTrain.delayOf(first, date) > 34 ||
          LiveTrain.delayOf(next, date) != 0) {
        date = date.add(const Duration(days: 1));
      }
      expect(arrivalDelay(journey, date, [first, next, later]), 70);
      expect(arrivalDelay(journey, date, [first, next]), 240);
    });

    test('claims open on arrival, close after 28 days and happen once', () {
      final date = dayWithDelay(t, (d) => d == 34);
      final j = Journey([leg]);
      final trip = ticket(const [
        TicketLeg(trainId: 'RM1', from: 'a', to: 'b'),
      ], date: date);
      DateTime after(int minutes) =>
          DateTime(date.year, date.month, date.day, 0, minutes);
      expect(trip.claimable(j, [t], after(693)), 0);
      expect(trip.claimable(j, [t], after(694)), 2000);
      expect(
        trip.claimable(j, [t], after(660).add(const Duration(days: 29))),
        0,
      );
      expect(trip.copyWith(claimCents: 2000).claimable(j, [t], after(800)), 0);
    });

    test('late trains stay on the board until they leave', () {
      final date = dayWithDelay(t, (d) => d == 17);
      List<Departure> board(int minute) => departuresFrom(
        [t],
        'a',
        date: date,
        now: DateTime(date.year, date.month, date.day, 0, minute),
      );
      expect(board(617).single.expected, 617);
      expect(board(618), isEmpty);
      expect(departuresFrom([t], 'b', date: date, now: date), isEmpty);
    });
  });

  test('refunds keep a fee and end at departure', () {
    final t = train('RM1', [('a', 600), ('b', 660)]);
    final j = Journey([JourneyLeg(train: t, from: 'a', to: 'b')]);
    const legs = [TicketLeg(trainId: 'RM1', from: 'a', to: 'b')];
    final before = DateTime(2026, 5, 20, 9, 59);
    expect(ticket(legs).refundAt(j, before), 3500);
    expect(ticket(legs).refundAt(j, DateTime(2026, 5, 20, 10)), isNull);
    expect(ticket(legs, type: FareType.offPeak).refundAt(j, before), 3000);
    expect(ticket(legs, type: FareType.advance).refundAt(j, before), isNull);
    expect(
      ticket(legs, type: FareType.offPeak, cents: 700).refundAt(j, before),
      0,
    );
  });

  group('passes', () {
    final pass = RailPass(
      id: 'p',
      from: 'a',
      to: 'b',
      kind: PassKind.week,
      start: DateTime(2026, 5, 18),
      cents: 1,
    );

    test('cover both directions on every day of their term', () {
      expect(pass.end, DateTime(2026, 5, 24));
      expect(pass.covers('b', 'a', DateTime(2026, 5, 24, 23)), isTrue);
      expect(pass.covers('a', 'b', DateTime(2026, 5, 25)), isFalse);
      expect(pass.covers('a', 'c', monday), isFalse);
    });

    test('a renewal starts the day after, other routes start today', () {
      final now = DateTime(2026, 5, 20, 12);
      expect(earliestStart([pass], 'b', 'a', now), DateTime(2026, 5, 25));
      expect(earliestStart([pass], 'a', 'c', now), DateTime(2026, 5, 20));
    });

    test('pay off after the priced number of trips', () {
      expect(passCents(PassKind.month, 1000), 28000);
      expect(breakEvenTrips(PassKind.month), 29);
    });
  });

  group('seats', () {
    SeatReservation? suggest(
      int count, {
      SeatWish wish = SeatWish.window,
      bool Function(String, int)? isTaken,
    }) => SeatPlan.suggest(
      coach: CoachClass.standard,
      count: count,
      wish: wish,
      isTaken: isTaken ?? (_, _) => false,
    );

    test('wishes steer the suggestion', () {
      expect(suggest(1), const SeatReservation('B', [1]));
      expect(suggest(1, wish: SeatWish.aisle)!.seats, [2]);
      expect(suggest(1, wish: SeatWish.table)!.seats, [13]);
      expect(suggest(1, wish: SeatWish.quiet)!.coach, 'Q');
    });

    test('two people sit on the same side of the aisle', () {
      final pair = suggest(2, isTaken: (_, s) => s == 1);
      expect(pair!.seats, [3, 4]);
    });

    test('a full train has no suggestion', () {
      expect(suggest(1, isTaken: (_, _) => true), isNull);
    });
  });

  test('insights count finished trips only', () {
    final t = train('RM1', [('a', 600), ('b', 660)]);
    const legs = [TicketLeg(trainId: 'RM1', from: 'a', to: 'b')];
    final insights = TravelInsights(
      tickets: [
        ticket(legs),
        ticket(legs, date: DateTime(2026, 7)),
        ticket(legs).copyWith(refundCents: 1),
      ],
      trains: [t],
      stations: const [
        Station(id: 'a', name: 'A', x: 0, y: 0),
        Station(id: 'b', name: 'B', x: 3, y: 4),
      ],
      now: DateTime(2026, 6),
    );
    expect(insights.trips, 1);
    expect(insights.km, 70);
    expect(insights.co2Saved, closeTo(9.52, 0.001));
    expect(insights.lastMonths(2, DateTime(2026, 6)), [
      (DateTime(2026, 5), 4000),
      (DateTime(2026, 6), 0),
    ]);
  });

  test('notices announce passes that end and skip renewed ones', () {
    RailPass pass(String id, DateTime start) => RailPass(
      id: id,
      from: 'a',
      to: 'b',
      kind: PassKind.week,
      start: start,
      cents: 1,
    );
    List<Notice> at(List<RailPass> passes, DateTime now) => noticesFor(
      tickets: const [],
      trains: const [],
      stations: const [],
      passes: passes,
      routes: const [],
      now: now,
    );
    final first = pass('1', monday);
    expect(at([first], DateTime(2026, 5, 20)), isEmpty);
    expect(at([first], DateTime(2026, 5, 21)).single.kind, NoticeKind.pass);
    expect(
      at([first, pass('2', DateTime(2026, 5, 25))], DateTime(2026, 5, 21)),
      isEmpty,
    );
  });
}
