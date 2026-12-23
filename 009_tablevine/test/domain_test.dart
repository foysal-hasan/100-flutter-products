import 'package:flutter_test/flutter_test.dart';
import 'package:tablevine/domain/activity.dart';
import 'package:tablevine/domain/availability.dart';
import 'package:tablevine/domain/booking.dart';
import 'package:tablevine/domain/dining_event.dart';
import 'package:tablevine/domain/guest.dart';
import 'package:tablevine/domain/table_alert.dart';
import 'package:tablevine/domain/venue.dart';
import 'package:tablevine/domain/venue_filter.dart';
import 'package:tablevine/domain/visit.dart';

const _hall = SeatingArea(
  name: 'Hall',
  isOutdoor: false,
  tables: [2, 2, 2, 2, 4, 4, 4, 6],
);

Venue _venue({
  String id = 'v',
  List<int> closed = const [],
  bool lunch = false,
  List<SeatingArea> seating = const [_hall],
  int deposit = 0,
  double rating = 4.5,
}) => Venue(
  id: id,
  name: 'Venue $id',
  cuisine: 'French',
  area: 'Harbour',
  about: '',
  chef: '',
  dressCode: '',
  rating: rating,
  reviewCount: 100,
  priceLevel: 2,
  color: 0,
  scene: 'arch',
  closedWeekdays: closed,
  servesLunch: lunch,
  depositPerGuest: deposit,
  freeCancelHours: 24,
  seating: seating,
  menu: const [],
  reviews: const [],
);

// A Wednesday.
final _day = DateTime(2026, 12, 16);

Booking _booking({
  String id = 'b',
  DateTime? at,
  int party = 2,
  String area = 'Hall',
  int deposit = 2000,
  String? eventId,
  int prepaid = 0,
}) => Booking(
  id: id,
  reference: 'TV-1',
  venueId: 'v',
  venueName: 'Venue',
  at: at ?? DateTime(2026, 12, 16, 19),
  minutes: 120,
  party: party,
  area: area,
  createdAt: _day,
  depositPerGuest: deposit,
  freeCancelHours: 24,
  eventId: eventId,
  prepaid: prepaid,
);

void main() {
  List<TableSlot> slots({
    Venue? venue,
    int party = 2,
    DateTime? now,
    List<Booking> bookings = const [],
    String? editingId,
  }) => availableSlots(
    venue: venue ?? _venue(),
    day: _day,
    party: party,
    now: now ?? _day,
    bookings: bookings,
    editingId: editingId,
  );

  group('availability', () {
    test('respects table sizes, closing days and the current time', () {
      expect(slots(party: 7), isEmpty);
      expect(slots(party: 0), isEmpty);
      expect(slots(venue: _venue(closed: [3])), isEmpty);
      expect(slots(now: DateTime(2026, 12, 16, 22)), isEmpty);
      final late = slots(now: DateTime(2026, 12, 16, 19));
      expect(late.every((s) => s.time.hour >= 19), isTrue);
    });

    test('is stable and never offers an area without a fitting table', () {
      const mixed = [
        _hall,
        SeatingArea(name: 'Bar', isOutdoor: false, tables: [2, 2]),
      ];
      final venue = _venue(seating: mixed);
      expect(slots(venue: venue), slots(venue: venue));
      expect(
        slots(venue: venue, party: 6).expand((s) => s.areas).toSet(),
        everyElement(_hall),
      );
    });

    test('lunch only where it is served', () {
      final noon = DateTime(2026, 12, 16, 12);
      expect(serviceTimes(_venue(lunch: true), _day), contains(noon));
      expect(serviceTimes(_venue(), _day), isNot(contains(noon)));
    });

    test('own bookings take tables, cancelled and edited ones do not', () {
      final offered = slots();
      final time = offered.first.time;
      final held = [
        for (var i = 0; i < _hall.tables.length; i++)
          _booking(id: '$i', at: time),
      ];
      bool has(List<TableSlot> list) => list.any((s) => s.time == time);
      expect(has(slots(bookings: held)), isFalse);
      expect(
        has(slots(bookings: [for (final b in held) b.cancel(_day)])),
        isTrue,
      );
    });

    test('held tables are released two days before', () {
      final early = DateTime(2026, 12);
      var released = 0;
      for (var i = 0; i < 12; i++) {
        final venue = _venue(id: 'x$i');
        final before = slots(venue: venue, now: early);
        final after = slots(venue: venue);
        final open = {for (final s in after) s.time};
        expect(open.containsAll(before.map((s) => s.time)), isTrue);
        released += after.length - before.length;
      }
      expect(released, greaterThan(0));
    });

    test('closest slots stay in order', () {
      TableSlot at(int h, int m) =>
          TableSlot(DateTime(2026, 12, 16, h, m), const [_hall]);
      final picked = closestSlots(
        [at(17, 30), at(18, 30), at(19, 30), at(21, 0)],
        DateTime(2026, 12, 16, 19),
        count: 2,
      );
      expect(picked, [at(18, 30), at(19, 30)]);
    });
  });

  group('booking rules', () {
    test('late cancellation charges the deposit', () {
      final booking = _booking(party: 3);
      expect(booking.feeAt(booking.freeUntil), 0);
      final late = booking.freeUntil.add(const Duration(minutes: 1));
      expect(booking.feeAt(late), 6000);
      expect(booking.cancel(late).fee, 6000);
    });

    test('event tickets lose half and cannot be moved', () {
      final booking = _booking(eventId: 'e', prepaid: 17001, deposit: 0);
      expect(booking.canChangeAt(_day), isFalse);
      expect(
        booking.feeAt(booking.at.subtract(const Duration(hours: 1))),
        8501,
      );
    });

    test('changes close two hours before', () {
      final booking = _booking();
      expect(booking.canChangeAt(DateTime(2026, 12, 16, 16, 59)), isTrue);
      expect(booking.canChangeAt(DateTime(2026, 12, 16, 17)), isFalse);
    });

    test('overlap ignores back-to-back tables', () {
      final booking = _booking();
      expect(booking.overlaps(DateTime(2026, 12, 16, 20, 30), 90), isTrue);
      expect(booking.overlaps(DateTime(2026, 12, 16, 21), 90), isFalse);
      expect(booking.overlaps(DateTime(2026, 12, 16, 17), 120), isFalse);
    });
  });

  test('event seats count own active tickets', () {
    final event = DiningEvent(
      id: 'e',
      venueId: 'v',
      title: '',
      summary: '',
      programme: const [],
      at: _day,
      minutes: 120,
      price: 100,
      capacity: 10,
      sold: 5,
    );
    final own = _booking(eventId: 'e', party: 3);
    expect(event.seatsLeft([own]), 2);
    expect(event.seatsLeft([own.cancel(_day)]), 5);
    expect(event.maxFor(const []), 5);
  });

  test('table needs add up across guests', () {
    const guests = [
      Guest(id: '1', name: 'A', needs: ['Vegan', 'Nut allergy'], note: ''),
      Guest(id: '2', name: 'B', needs: ['Vegan'], note: ''),
    ];
    expect(tableNeeds(guests, ['Gluten free']), {
      'Vegan': 2,
      'Gluten free': 1,
      'Nut allergy': 1,
    });
  });

  test('alerts only match inside their window and expire', () {
    TableAlert alert(int from, int to) => TableAlert(
      id: 'a',
      venueId: 'v',
      day: _day,
      party: 2,
      fromHour: from,
      toHour: to,
      createdAt: _day,
    );
    final matches = alert(18, 20).matches(_venue(), const [], _day);
    expect(matches, isNotEmpty);
    expect(
      matches.every(
        (s) => s.time.hour >= 18 && !s.time.isAfter(DateTime(2026, 12, 16, 20)),
      ),
      isTrue,
    );
    expect(alert(18, 20).isExpiredAt(DateTime(2026, 12, 16, 20, 29)), isFalse);
    expect(alert(18, 20).isExpiredAt(DateTime(2026, 12, 16, 20, 30)), isTrue);
  });

  test('diary statistics use guests, not visits, for the average', () {
    Visit visit(String id, int party, int spent, DateTime at) => Visit(
      id: id,
      bookingId: id,
      venueId: 'v',
      at: at,
      party: party,
      stars: 4,
      spent: spent,
      bestDish: '',
      note: '',
    );
    final stats = DiningStats.from(
      [
        visit('1', 2, 10000, DateTime(2026, 12, 2)),
        visit('2', 4, 8000, DateTime(2026, 11, 2)),
        visit('3', 4, 0, DateTime(2026, 11, 3)),
        visit('4', 2, 9000, DateTime(2025)),
      ],
      [_venue()],
      _day,
    );
    expect(stats.visits, 3);
    expect(stats.perPerson, 3000);
    expect(stats.months.last.$2, 1);
    expect(stats.byCuisine.single, ('French', 3));
  });

  test('inbox reminds, warns about deadlines and asks for the diary', () {
    final now = DateTime(2026, 12, 16, 12);
    final activity = buildActivity(
      bookings: [
        _booking(id: 'soon'),
        _booking(id: 'deadline', at: DateTime(2026, 12, 18, 11)),
        _booking(id: 'past', at: DateTime(2026, 12, 10, 19)),
      ],
      alerts: const [],
      venues: const [],
      visits: const [],
      reminderLead: const Duration(hours: 24),
      now: now,
    );
    expect(activity.map((a) => a.id).toSet(), {
      'soon-soon',
      'deadline-deadline',
      'diary-past',
    });
  });

  test('filter combines price, fee and search', () {
    final cheap = _venue(id: 'a', rating: 4);
    final strict = _venue(id: 'b', deposit: 1000, rating: 5);
    const filter = VenueFilter(sort: VenueSort.rating);
    expect(filter.apply([cheap, strict]), [strict, cheap]);
    expect(filter.copyWith(noDeposit: true).apply([cheap, strict]), [cheap]);
    expect(filter.copyWith(query: 'venue b').matches(cheap), isFalse);
    expect(filter.copyWith(outdoorOnly: true).apply([cheap]), isEmpty);
  });
}
