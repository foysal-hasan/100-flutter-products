import 'package:flutter_test/flutter_test.dart';
import 'package:wanderly/domain/alerts.dart';
import 'package:wanderly/domain/booking.dart';
import 'package:wanderly/domain/currency.dart';
import 'package:wanderly/domain/destination.dart';
import 'package:wanderly/domain/expense.dart';
import 'package:wanderly/domain/planner.dart';
import 'package:wanderly/domain/travel_stats.dart';
import 'package:wanderly/domain/trip.dart';

Activity act(String id, int day, int start, int length, {double cost = 0}) =>
    Activity(
      id: id,
      day: day,
      minutes: start,
      duration: length,
      title: id,
      kind: ActivityKind.sight,
      cost: cost,
    );

Trip tripWith({
  List<Activity> activities = const [],
  DateTime? start,
  int days = 3,
  double budget = 1000,
  List<Traveller> companions = const [
    Traveller(id: 'p', name: 'Priya'),
    Traveller(id: 't', name: 'Tom'),
  ],
}) => Trip(
  id: 'trip',
  title: 'Trip',
  place: 'Kyoto, Japan',
  start: start ?? DateTime(2026, 5, 10),
  days: days,
  budget: budget,
  color: 0,
  activities: activities,
  companions: companions,
);

Expense spend(int cents, String by, List<String> shared, {double rate = 1}) =>
    Expense(
      id: '$cents$by',
      tripId: 'trip',
      title: 'A "quoted" title',
      category: ActivityKind.food,
      cents: cents,
      currency: 'USD',
      rate: rate,
      date: DateTime(2026, 5, 10),
      paidBy: by,
      sharedBy: shared,
    );

Booking booking({
  DateTime? start,
  DateTime? end,
  DateTime? cancelBy,
  BookingKind kind = BookingKind.tour,
  bool cancelled = false,
  bool paid = false,
}) => Booking(
  id: 'b',
  tripId: 'trip',
  kind: kind,
  title: 'Boat',
  provider: 'Harbour',
  code: 'AB1',
  start: start ?? DateTime(2026, 5, 10, 12),
  end: end ?? DateTime(2026, 5, 10, 14),
  cost: 90.5,
  cancelBy: cancelBy,
  cancelled: cancelled,
  paid: paid,
);

void main() {
  group('planner', () {
    test('back-to-back activities do not clash, overlapping ones do', () {
      final a = act('a', 0, 600, 60);
      expect(a.clashesWith(act('b', 0, 660, 60)), isFalse);
      expect(a.clashesWith(act('b', 0, 659, 60)), isTrue);
      expect(a.clashesWith(act('b', 1, 600, 60)), isFalse);
      expect(a.clashesWith(a), isFalse);
    });

    test('the next free slot skips activities and bookings', () {
      final trip = tripWith(
        activities: [act('a', 0, 540, 60), act('b', 0, 630, 90)],
      );
      expect(nextFreeSlot(trip, [], 0), 720);
      expect(nextFreeSlot(trip, [], 0, duration: 30), 600);
      expect(nextFreeSlot(trip, [booking()], 0), 840);
      expect(nextFreeSlot(trip, [booking(cancelled: true)], 0), 720);
      expect(nextFreeSlot(trip, [], 1), 540);
    });

    test('suggested starts are on the quarter hour', () {
      final trip = tripWith(activities: [act('a', 0, 540, 65)]);
      expect(nextFreeSlot(trip, [], 0), 615);
    });

    test('a full day has no free slot', () {
      final trip = tripWith(activities: [act('a', 0, 0, 1380)]);
      expect(nextFreeSlot(trip, [], 0), isNull);
    });

    test('the agenda merges bookings by start time', () {
      final trip = tripWith(
        activities: [act('late', 0, 900, 60), act('early', 0, 480, 60)],
      );
      final agenda = agendaOf(trip, [booking()], 0);
      expect(agenda.map((e) => e.minutes), [480, 720, 900]);
      expect(shareText(trip, [booking()]), contains('12:00  Boat'));
    });

    test('shortening a trip moves later activities to the last day', () {
      final trip = tripWith(
        activities: [act('a', 2, 600, 60)],
      ).withJournal(const JournalEntry(day: 2, text: 'Hi', mood: 4));
      expect(trip.activitiesBeyond(2), 1);
      final shorter = trip.resized(2);
      expect(shorter.activities.single.day, 1);
      expect(shorter.journal, isEmpty);
    });

    test('a duplicate starts clean', () {
      final trip = tripWith(
        activities: [act('a', 0, 600, 60).copyWith(done: true)],
      );
      final copy = trip.duplicate(id: 'new', start: DateTime(2027));
      expect(copy.activities.single.done, isFalse);
      expect(copy.activities.single.id, isNot('a'));
      expect(copy.end, DateTime(2027, 1, 3));
    });

    test('blank journal text removes the entry', () {
      final trip = tripWith()
          .withJournal(const JournalEntry(day: 0, text: 'Hi', mood: 4))
          .withJournal(const JournalEntry(day: 0, text: ' ', mood: 4));
      expect(trip.journal, isEmpty);
    });

    test('suggestions skip what is already packed', () {
      final trip = tripWith().copyWith(
        packing: const [PackingItem(id: '1', name: 'passport')],
      );
      expect(
        packingSuggestions(trip)['Essentials'],
        isNot(contains('Passport')),
      );
    });
  });

  group('money', () {
    const all = ['me', 'p', 't'];

    test('shares add up to the total to the cent', () {
      final e = spend(10000, 'me', all);
      expect(e.shares.values.toList(), [3334, 3333, 3333]);
      expect(spend(5400, 'me', all, rate: 0.0067).tripCents, 36);
    });

    test('balances sum to zero and settle with few repayments', () {
      final ledger = Ledger(tripWith(), [
        spend(10000, 'me', all),
        spend(500, 'p', all),
      ]);
      expect(ledger.balances.values.reduce((a, b) => a + b), 0);
      expect(ledger.settlements, hasLength(2));
      expect(ledger.settlements.every((s) => s.to == 'me'), isTrue);
    });

    test('recording the repayments clears the debt but not the spending', () {
      final expenses = [spend(9000, 'me', all)];
      final open = Ledger(tripWith(), expenses).settlements;
      final settled = Ledger(tripWith(), [
        ...expenses,
        for (final s in open)
          Expense(
            id: s.from,
            tripId: 'trip',
            title: 'Repayment',
            category: ActivityKind.food,
            cents: s.cents,
            currency: 'USD',
            date: DateTime(2026),
            paidBy: s.from,
            sharedBy: [s.to],
            isRepayment: true,
          ),
      ]);
      expect(settled.settlements, isEmpty);
      expect(settled.totalCents, 9000);
    });

    test('the daily allowance counts the days that are left', () {
      final ledger = Ledger(tripWith(), [spend(10000, 'me', all)]);
      expect(ledger.allowanceCents(DateTime(2026, 5)), 30000);
      expect(ledger.allowanceCents(DateTime(2026, 5, 12)), 90000);
      expect(ledger.allowanceCents(DateTime(2026, 5, 13)), isNull);
      expect(
        Ledger(
          tripWith(budget: 50),
          ledger.expenses,
        ).allowanceCents(DateTime(2026, 5)),
        0,
      );
    });

    test('CSV escapes quotes and leaves out repayments', () {
      final csv = Ledger(tripWith(), [spend(1250, 'me', all)]).toCsv();
      expect(
        csv.split('\n').last,
        '2026-05-10,"A ""quoted"" title",food,12.50,USD,12.50',
      );
    });

    test('currency rates are consistent both ways', () {
      expect(Currencies.rate('EUR', 'EUR'), 1);
      expect(
        Currencies.rate('EUR', 'JPY') * Currencies.rate('JPY', 'EUR'),
        closeTo(1, 1e-9),
      );
    });
  });

  group('bookings', () {
    final now = DateTime(2026, 5, 5, 12);

    test('the refund window includes its last moment', () {
      expect(booking(cancelBy: now).isRefundable(now), isTrue);
      expect(
        booking(
          cancelBy: now,
        ).isRefundable(now.add(const Duration(seconds: 1))),
        isFalse,
      );
      expect(booking().isRefundable(now), isFalse);
    });

    test('checkout on the morning after the trip is inside it', () {
      final trip = tripWith();
      expect(booking(end: DateTime(2026, 5, 13, 10)).isOutside(trip), isFalse);
      expect(booking(end: DateTime(2026, 5, 14)).isOutside(trip), isTrue);
      expect(booking(start: DateTime(2026, 5, 9)).isOutside(trip), isTrue);
    });

    test('a stay counts nights across midnight', () {
      final stay = booking(
        kind: BookingKind.stay,
        start: DateTime(2026, 5, 10, 22),
        end: DateTime(2026, 5, 12, 9),
      );
      expect(stay.nights, 2);
    });

    test('paying creates an expense shared by everyone', () {
      final e = booking().toExpense(tripWith(), now);
      expect(e.cents, 9050);
      expect(e.sharedBy, ['me', 'p', 't']);
    });
  });

  group('alerts', () {
    final now = DateTime(2026, 5, 5, 12);
    List<AlertKind> kinds({
      Trip? trip,
      List<Booking> bookings = const [],
      List<Expense> expenses = const [],
      DateTime? passport,
      int reminderDays = 14,
    }) => [
      for (final a in alertsFor(
        trips: [trip ?? tripWith()],
        bookings: bookings,
        expenses: expenses,
        now: now,
        passportExpiry: passport,
        reminderDays: reminderDays,
      ))
        a.kind,
    ];

    test('departure respects the reminder window', () {
      expect(kinds(), [AlertKind.departure]);
      expect(kinds(reminderDays: 3), isEmpty);
    });

    test('passport must outlast the trip by six months', () {
      expect(
        passportTooShort(DateTime(2026, 11, 11), DateTime(2026, 5, 12)),
        isTrue,
      );
      expect(
        passportTooShort(DateTime(2026, 11, 12), DateTime(2026, 5, 12)),
        isFalse,
      );
      expect(kinds(passport: DateTime(2026, 8)), contains(AlertKind.passport));
    });

    test('bookings raise payment and refund deadlines once', () {
      final due = booking(cancelBy: DateTime(2026, 5, 7));
      expect(
        kinds(bookings: [due]),
        containsAll([AlertKind.refund, AlertKind.payment]),
      );
      expect(kinds(bookings: [due.copyWith(cancelled: true)]), [
        AlertKind.departure,
      ]);
    });

    test('spending past 80 percent of the budget is flagged', () {
      expect(
        kinds(
          expenses: [
            spend(79900, 'me', ['me']),
          ],
        ),
        isNot(contains(AlertKind.budget)),
      );
      expect(
        kinds(
          expenses: [
            spend(80000, 'me', ['me']),
          ],
        ),
        contains(AlertKind.budget),
      );
    });

    test('finished trips only ask to settle up', () {
      final past = tripWith(start: DateTime(2026, 4));
      expect(kinds(trip: past), isEmpty);
      expect(
        kinds(
          trip: past,
          expenses: [
            spend(900, 'me', ['me', 'p']),
          ],
        ),
        [AlertKind.settle],
      );
    });
  });

  test('statistics split a trip across months and ignore future trips', () {
    final stats = TravelStats(
      trips: [
        tripWith(start: DateTime(2026, 1, 30), days: 4),
        tripWith(start: DateTime(2027)),
      ],
      expenses: [
        spend(40000, 'me', ['me']),
      ],
      currency: 'USD',
      now: DateTime(2026, 6),
    );
    expect(stats.daysAway, 4);
    expect(stats.daysPerMonth(2026).take(3), [2, 2, 0]);
    expect(stats.perDay, 100);
    expect(stats.countries, {'Japan'});
  });

  test('explore filters combine month, cost, sights and saved', () {
    const kyoto = Destination(
      id: 'k',
      name: 'Kyoto',
      country: 'Japan',
      style: 'City',
      about: '',
      dailyCost: 180,
      color: 0,
      bestMonths: [4],
      saved: true,
      places: [
        Place(
          name: 'Moss Garden',
          kind: ActivityKind.sight,
          about: '',
          duration: 60,
          cost: 0,
        ),
      ],
    );
    expect(const DestinationFilter(query: 'moss').apply([kyoto]), [kyoto]);
    expect(const DestinationFilter(month: 5).apply([kyoto]), isEmpty);
    expect(const DestinationFilter(maxDaily: 179).apply([kyoto]), isEmpty);
    expect(const DestinationFilter(savedOnly: true).apply([kyoto]), [kyoto]);
    expect(const DestinationFilter(month: 4).activeCount, 1);
  });
}
