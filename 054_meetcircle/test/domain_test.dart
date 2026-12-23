import 'package:meetcircle/domain/attendance.dart';
import 'package:meetcircle/domain/circle.dart';
import 'package:meetcircle/domain/discovery.dart';
import 'package:meetcircle/domain/host_stats.dart';
import 'package:meetcircle/domain/inbox.dart';
import 'package:meetcircle/domain/meetup.dart';
import 'package:meetcircle/domain/member.dart';
import 'package:meetcircle/domain/place.dart';

import 'support/test_app.dart';

final now = DateTime(2026, 5, 20, 12); // A Wednesday.
const place = Place(name: 'Hall', address: 'Main Street 1', x: 0.2, y: -0.3);

Rsvp rsvp(
  String id, {
  RsvpStatus status = RsvpStatus.going,
  int guests = 0,
  bool isCheckedIn = false,
}) => Rsvp(
  memberId: id,
  status: status,
  at: now.subtract(const Duration(days: 1)),
  guests: guests,
  isCheckedIn: isCheckedIn,
);

Meetup event({
  String id = 'e',
  String host = 'ann',
  int capacity = 4,
  Duration startsIn = const Duration(days: 1),
  double hours = 2,
  List<Rsvp> rsvps = const [],
  List<BringItem> items = const [],
  List<EventPost> posts = const [],
  int price = 0,
  int closes = 0,
  Category category = Category.music,
  Place at = place,
}) => Meetup(
  id: id,
  title: 'Jam $id',
  about: '',
  category: category,
  place: at,
  startsAt: now.add(startsIn),
  endsAt: now.add(startsIn + Duration(minutes: (hours * 60).round())),
  hostId: host,
  capacity: capacity,
  priceCents: price,
  closesHoursBefore: closes,
  rsvps: [rsvp(host), ...rsvps],
  items: items,
  posts: posts,
);

void main() {
  group('seats', () {
    test('guests take seats too', () {
      final joined = event().answer(me, now: now, guests: 2);
      expect(joined.isGoing, isTrue);
      expect(joined.isFull, isTrue);
    });

    test('a party that does not fit waits, however many seats are left', () {
      final waiting = event(capacity: 3).answer(me, now: now, guests: 2);
      expect(waiting.mine!.status, RsvpStatus.waitlist);
      expect(waiting.spotsLeft, 2);
      expect(waiting.waitlistPosition(me), 1);
    });

    test('a freed seat goes to the first party that fits', () {
      final full = event(
        capacity: 2,
        rsvps: [
          rsvp('bo'),
          rsvp('cy', status: RsvpStatus.waitlist, guests: 1),
          rsvp(me, status: RsvpStatus.waitlist),
        ],
      );
      final after = full.withdraw('bo', now);
      expect(after.rsvpOf('cy')!.status, RsvpStatus.waitlist);
      expect(after.isGoing, isTrue);
      expect(after.mine!.promotedAt, now);
    });

    test('dropping a guest lets the next person in', () {
      final full = event(
        capacity: 3,
        rsvps: [
          rsvp(me, guests: 1),
          rsvp('bo', status: RsvpStatus.waitlist),
        ],
      );
      final after = full.answer(me, now: now);
      expect(after.rsvpOf('bo')!.status, RsvpStatus.going);
      expect(after.seatsTaken, 3);
    });

    test('changing guests keeps the place in line', () {
      final line = event(
        capacity: 1,
        rsvps: [
          rsvp(me, status: RsvpStatus.waitlist),
          rsvp('bo', status: RsvpStatus.waitlist),
        ],
      );
      final after = line.answer(me, now: now, guests: 1);
      expect(after.waitlistPosition(me), 1);
      expect(after.mine!.guests, 1);
    });

    test('maybe holds no seat', () {
      final maybe = event(capacity: 2).answer(me, now: now, isMaybe: true);
      expect(maybe.spotsLeft, 1);
    });

    test('closed, cancelled and own events take no answers', () {
      final closed = event(closes: 24);
      expect(closed.answer(me, now: now), closed);
      final cancelled = event().copyWith(cancelReason: 'Rain');
      expect(cancelled.answer(me, now: now), cancelled);
      final own = event(host: me);
      expect(own.withdraw(me, now), own, reason: 'the host stays');
    });

    test('leaving gives claimed items back', () {
      final claimed = event(
        rsvps: [rsvp(me)],
        items: const [BringItem(id: 'i', label: 'Ice')],
      ).toggleClaim('i', me);
      expect(claimed.items.single.claimedBy, me);
      expect(claimed.toggleClaim('i', 'ann'), claimed, reason: 'taken');
      expect(claimed.withdraw(me, now).items.single.claimedBy, isNull);
    });
  });

  group('time', () {
    test('back-to-back events do not clash', () {
      final a = event(id: 'a', rsvps: [rsvp(me)]);
      final next = event(id: 'b', startsIn: const Duration(hours: 26));
      final during = event(id: 'c', startsIn: const Duration(hours: 25));
      expect(clashes(next, [a], me), isEmpty);
      expect(clashes(during, [a], me).single.id, 'a');
    });

    test('check-in opens an hour before the start', () {
      final soon = event(
        startsIn: const Duration(hours: 1),
        rsvps: [rsvp('bo')],
      );
      expect(soon.toggleCheckIn('bo', now).rsvpOf('bo')!.isCheckedIn, isTrue);
      final early = now.subtract(const Duration(minutes: 1));
      expect(soon.toggleCheckIn('bo', early), soon);
    });

    test('one review, by people who went, within two weeks', () {
      final past = event(
        startsIn: const Duration(days: -14),
        rsvps: [
          rsvp(me),
          rsvp('bo', status: RsvpStatus.maybe),
        ],
      );
      expect(past.canReview(me, now), isTrue);
      expect(past.canReview('bo', now), isFalse);
      expect(past.canReview('ann', now), isFalse, reason: 'own event');
      expect(past.canReview(me, now.add(const Duration(hours: 3))), isFalse);
      final reviewed = past.review(Review(by: me, stars: 4, at: now));
      expect(reviewed.rating, 4);
      expect(reviewed.canReview(me, now), isFalse);
    });

    test('schedules are checked', () {
      String? check(int start, int end, {int closes = 0}) => validateSchedule(
        startsAt: now.add(Duration(hours: start)),
        endsAt: now.add(Duration(hours: end)),
        now: now,
        closesHoursBefore: closes,
      );
      expect(check(1, 3), isNull);
      expect(check(0, 3), isNotNull);
      expect(check(3, 3), isNotNull);
      expect(check(1, 26), isNotNull);
      expect(check(12, 14, closes: 12), isNotNull);
    });

    test('weekend means the next or the current one', () {
      final saturday = DateTime(2026, 5, 23, 10);
      final sunday = DateTime(2026, 5, 24, 22);
      expect(When.weekend.contains(saturday, now), isTrue);
      expect(When.weekend.contains(sunday, now), isTrue);
      expect(When.weekend.contains(DateTime(2026, 5, 25), now), isFalse);
      expect(When.weekend.contains(sunday, DateTime(2026, 5, 24, 9)), isTrue);
      expect(When.today.contains(DateTime(2026, 5, 21), now), isFalse);
    });
  });

  group('discovery', () {
    const far = Place(name: 'Far', address: 'Away', x: 4, y: -4);
    final events = [
      event(id: 'far', at: far),
      event(id: 'near', startsIn: const Duration(days: 3), price: 500),
      event(id: 'gone', startsIn: const Duration(hours: -1)),
      event(id: 'full', capacity: 1, startsIn: const Duration(days: 2)),
      event(id: 'hidden'),
    ];
    List<String> find(EventFilter filter) => discover(
      events,
      filter,
      now: now,
      home: Area.oldTown,
      isHidden: (e) => e.id == 'hidden',
    ).map((e) => e.id).toList();

    test('started and hidden events are left out', () {
      expect(find(const EventFilter()), ['far', 'full', 'near']);
    });

    test('filters combine', () {
      expect(find(const EventFilter(maxDistance: 2)), ['full', 'near']);
      expect(find(const EventFilter(onlyFree: true, onlyOpen: true)), ['far']);
      expect(find(const EventFilter(when: When.tomorrow)), ['far']);
      expect(find(const EventFilter(query: 'main jam near')), ['near']);
      expect(find(const EventFilter(sort: EventSort.nearest)).last, 'far');
    });

    test('distances read naturally', () {
      expect(distanceLabel(0.42, isMetric: true), '400 m');
      expect(distanceLabel(2.44, isMetric: true), '2.4 km');
      expect(distanceLabel(1.609344, isMetric: false), '1.0 mi');
    });
  });

  group('circles', () {
    const open = Circle(
      id: 'c',
      name: 'Club',
      about: '',
      category: Category.art,
      area: Area.canal,
      organizerId: 'ann',
      memberIds: ['ann'],
    );

    test('private circles take requests', () {
      expect(open.join(me, now).isMember, isTrue);
      final asked = open.copyWith(isPrivate: true).join(me, now, note: ' Hi ');
      expect(asked.isMember, isFalse);
      expect(asked.requests.single.note, 'Hi');
      expect(asked.join(me, now), asked, reason: 'only once');
      expect(asked.decide(me, isAccepted: true).isMember, isTrue);
      expect(asked.decide(me, isAccepted: false).isRequested, isFalse);
    });

    test('the organiser cannot leave', () {
      expect(open.leave('ann'), open);
    });
  });

  test('the inbox tells what matters', () {
    final notices = buildInbox(
      events: [
        event(
          id: 'soon',
          rsvps: [rsvp(me)],
          posts: [
            EventPost(
              id: 'p',
              authorId: 'ann',
              text: 'Doors at 6',
              at: now,
              isAnnouncement: true,
            ),
          ],
        ),
        event(
          id: 'off',
          rsvps: [rsvp(me)],
        ).copyWith(cancelReason: 'Rain', changedAt: now),
        event(id: 'mine', host: me, rsvps: [rsvp('bo'), rsvp('rex')]),
        event(
          id: 'past',
          startsIn: const Duration(days: -2),
          rsvps: [rsvp(me)],
        ),
      ],
      circles: [
        Circle(
          id: 'c',
          name: 'Club',
          about: '',
          category: Category.art,
          area: Area.canal,
          organizerId: me,
          requests: [JoinRequest(memberId: 'bo', at: now)],
        ),
      ],
      now: now,
      reminderLead: const Duration(days: 1),
      isBlocked: (id) => id == 'rex',
    );
    expect(
      notices.map((n) => n.kind),
      unorderedEquals([
        NoticeKind.reminder,
        NoticeKind.announcement,
        NoticeKind.cancelled,
        NoticeKind.answer,
        NoticeKind.review,
        NoticeKind.joinRequest,
      ]),
    );
  });

  test('host figures count arrivals and round money in cents', () {
    final stats = HostStats.of([
      event(
        host: me,
        capacity: 8,
        price: 333,
        startsIn: const Duration(days: -3),
        rsvps: [rsvp('bo', guests: 1, isCheckedIn: true), rsvp('cy')],
      ).copyWith(
        reviews: [Review(by: 'bo', stars: 5, at: now)],
      ),
      event(host: me),
    ], now);
    expect((stats.hosted, stats.guests, stats.earnedCents), (1, 2, 666));
    expect(stats.fillRate, 0.5);
    expect(stats.showRate, closeTo(2 / 3, 1e-9));
    expect(stats.rating, 5);
  });
}
