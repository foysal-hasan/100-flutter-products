import 'package:flutter_test/flutter_test.dart';
import 'package:stayza/domain/availability.dart';
import 'package:stayza/domain/booking.dart';
import 'package:stayza/domain/conversation.dart';
import 'package:stayza/domain/listing.dart';
import 'package:stayza/domain/notices.dart';
import 'package:stayza/domain/pricing.dart';
import 'package:stayza/domain/review.dart';
import 'package:stayza/domain/search.dart';
import 'package:stayza/domain/wishlist.dart';

Listing home({
  String id = '1',
  double nightly = 100,
  CancelPolicy policy = CancelPolicy.flexible,
  int minNights = 1,
  bool pets = false,
  List<DateSpan> blocked = const [],
}) => Listing(
  id: id,
  title: 'Hut',
  city: 'Oslo',
  type: 'Cabin',
  host: 'Ada Berg',
  nightly: nightly,
  cleaningFee: 30,
  guests: 4,
  bedrooms: 1,
  amenities: const ['Wifi'],
  color: 0xFF000000,
  policy: policy,
  minNights: minNights,
  petsAllowed: pets,
  blocked: blocked,
);

Booking stay({
  String id = 'b',
  DateTime? checkIn,
  DateTime? checkOut,
  double total = 200,
  int? paidCents,
  DateTime? bookedAt,
}) => Booking(
  id: id,
  listingId: '1',
  checkIn: checkIn ?? DateTime(2026, 5, 20, 15),
  checkOut: checkOut ?? DateTime(2026, 5, 23, 11),
  guests: 2,
  total: total,
  paidCents: paidCents,
  bookedAt: bookedAt ?? DateTime(2026, 4),
);

DateSpan span(int from, int to) =>
    DateSpan(DateTime(2026, 5, from), DateTime(2026, 5, to));

void main() {
  group('pricing', () {
    test('fees apply, and the weekly discount starts at seven nights', () {
      expect(StayQuote(listing: home(), nights: 2).total, 254);
      expect(StayQuote(listing: home(), nights: 6).discount, 0);
      expect(StayQuote(listing: home(), nights: 7).total, 735.6);
    });

    test('totals are whole cents', () {
      final quote = StayQuote(listing: home(nightly: 33.33), nights: 3);
      expect(quote.serviceFee, 12);
      expect(quote.totalCents, 14199);
    });

    test('the better discount wins, they never add up', () {
      final weekly = StayQuote(listing: home(), nights: 7, promoRate: 0.05);
      expect(weekly.discount, 70);
      expect(weekly.isPromoApplied, isFalse);
      final promo = StayQuote(listing: home(), nights: 7, promoRate: 0.15);
      expect(promo.discount, 105);
      expect(promo.isPromoApplied, isTrue);
    });

    test('promo codes check nights and history', () {
      expect(Promo.problem('nope', nights: 3, pastStays: 0), isNotNull);
      expect(Promo.problem(' hello10 ', nights: 2, pastStays: 4), isNull);
      expect(Promo.problem('HELLO10', nights: 1, pastStays: 0), isNotNull);
      expect(Promo.problem('FIRSTKEY', nights: 1, pastStays: 0), isNull);
      expect(Promo.problem('FIRSTKEY', nights: 1, pastStays: 1), isNotNull);
    });
  });

  group('availability', () {
    final now = DateTime(2026, 5, 2, 13);

    test('back-to-back stays share a day, not a night', () {
      final booking = stay();
      expect(
        booking.overlaps(DateTime(2026, 5, 23), DateTime(2026, 5, 25)),
        isFalse,
      );
      expect(
        booking.overlaps(DateTime(2026, 5, 22), DateTime(2026, 5, 25)),
        isTrue,
      );
    });

    test('a cancelled stay frees its nights', () {
      final cancelled = stay().copyWith(refundCents: 0);
      expect(takenSpans(home(), [cancelled]), isEmpty);
      expect(takenSpans(home(), [stay()]), [span(20, 23)]);
      expect(takenSpans(home(), [stay()], ignore: 'b'), isEmpty);
    });

    test('rules reject past, short and taken stays', () {
      final listing = home(minNights: 2, blocked: [span(10, 12)]);
      final taken = takenSpans(listing, const []);
      String? check(DateSpan s) => stayProblem(listing, taken, s, now: now);
      expect(check(span(1, 4)), contains('past'));
      expect(check(span(5, 6)), contains('at least 2'));
      expect(check(span(9, 11)), contains('taken'));
      expect(check(span(8, 10)), isNull);
      expect(check(span(12, 14)), isNull);
      expect(check(span(2, 4)), isNull, reason: 'same-day check-in');
    });

    test('the next opening jumps over taken nights', () {
      final listing = home(blocked: [span(4, 8)]);
      final taken = takenSpans(listing, const []);
      expect(nextOpening(listing, taken, now: now, nights: 3), span(8, 11));
      expect(nextOpening(listing, taken, now: now, nights: 1), span(3, 4));
      final full = [DateSpan(DateTime(2026), DateTime(2029))];
      expect(nextOpening(listing, full, now: now, nights: 1), isNull);
    });
  });

  group('cancellation', () {
    test('flexible is free until 24 hours before check-in', () {
      final edge = DateTime(2026, 5, 19, 15);
      expect(stay().refundIfCancelled(CancelPolicy.flexible, edge), 20000);
      expect(
        stay().refundIfCancelled(
          CancelPolicy.flexible,
          edge.add(const Duration(minutes: 1)),
        ),
        0,
      );
    });

    test('moderate returns half in the last five days', () {
      expect(
        stay().refundIfCancelled(CancelPolicy.moderate, DateTime(2026, 5, 18)),
        10000,
      );
      expect(
        stay().refundIfCancelled(CancelPolicy.moderate, DateTime(2026, 5, 21)),
        0,
      );
    });

    test('strict gives 48 hours to change your mind', () {
      final booking = stay(bookedAt: DateTime(2026, 5));
      int refund(DateTime now) =>
          booking.refundIfCancelled(CancelPolicy.strict, now);
      expect(refund(DateTime(2026, 5, 3)), 20000);
      expect(refund(DateTime(2026, 5, 4)), 10000);
      expect(refund(DateTime(2026, 5, 15)), 0);
    });

    test('a half-paid stay never refunds more than was paid', () {
      final half = stay(paidCents: 10000);
      expect(
        half.refundIfCancelled(CancelPolicy.flexible, DateTime(2026, 5)),
        10000,
      );
      expect(
        half.refundIfCancelled(CancelPolicy.moderate, DateTime(2026, 5, 18)),
        0,
      );
      expect(half.dueCents, 10000);
      expect(half.copyWith(refundCents: 0).dueCents, 0);
    });
  });

  group('trip rules', () {
    test('phases follow the check-in and check-out hours', () {
      expect(stay().phase(DateTime(2026, 5, 20, 14)), StayPhase.upcoming);
      expect(stay().phase(DateTime(2026, 5, 20, 15)), StayPhase.current);
      expect(stay().phase(DateTime(2026, 5, 23, 11)), StayPhase.past);
    });

    test('access opens and changes close two days ahead', () {
      expect(stay().showsAccess(DateTime(2026, 5, 18, 14)), isFalse);
      expect(stay().showsAccess(DateTime(2026, 5, 18, 15)), isTrue);
      expect(stay().canChange(DateTime(2026, 5, 18, 15)), isTrue);
      expect(stay().canChange(DateTime(2026, 5, 18, 16)), isFalse);
    });

    test('reviews are open for 14 days after check-out', () {
      expect(stay().canReview(DateTime(2026, 5, 22)), isFalse);
      expect(stay().canReview(DateTime(2026, 6, 6, 10)), isTrue);
      expect(stay().canReview(DateTime(2026, 6, 6, 11)), isFalse);
    });

    test('infants do not count, and pets need permission', () {
      const party = GuestParty(adults: 3, children: 1, infants: 2);
      expect(party.problemFor(home()), isNull);
      expect(party.copyWith(children: 2).problemFor(home()), isNotNull);
      expect(party.copyWith(pets: 1).problemFor(home()), isNotNull);
      expect(party.copyWith(pets: 1).problemFor(home(pets: true)), isNull);
    });
  });

  test('search combines filters, dates and order', () {
    final homes = [
      home(nightly: 200),
      home(id: '2', policy: CancelPolicy.strict),
      home(id: '3', nightly: 150, blocked: [span(10, 12)]),
    ];
    List<String> ids(StayFilter f) => [
      for (final l in searchStays(
        homes,
        f,
        bookings: const [],
        reviews: const [],
      ))
        l.id,
    ];
    expect(ids(const StayFilter(sort: StaySort.cheapest)), ['2', '3', '1']);
    expect(ids(StayFilter(dates: span(9, 11))), ['1', '2']);
    expect(ids(const StayFilter(freeCancellation: true)), ['1', '3']);
    expect(ids(const StayFilter(guests: 5)), isEmpty);
    expect(ids(const StayFilter(guests: 4, amenities: {'Wifi'})), hasLength(3));
  });

  test('ratings average, count stars and need volume to be a favourite', () {
    Review review(int stars, [int day = 1]) => Review(
      id: '$stars$day',
      listingId: '1',
      author: 'A',
      rating: stars,
      text: 'Nice pool',
      date: DateTime(2026, 5, day),
    );
    expect(const RatingSummary([]).label, 'New');
    expect(RatingSummary([review(5), review(4)]).label, '4.5');
    expect(
      RatingSummary([for (var i = 1; i < 4; i++) review(5, i)]).isFavourite,
      isFalse,
    );
    expect(
      RatingSummary([for (var i = 1; i < 5; i++) review(5, i)]).isFavourite,
      isTrue,
    );
    expect(
      filterReviews([
        review(5),
        review(3, 2),
      ], sort: ReviewSort.lowest).first.rating,
      3,
    );
    expect(filterReviews([review(5)], query: 'POOL', stars: 5), hasLength(1));
  });

  test('wishlists toggle homes', () {
    const list = Wishlist(id: 'w', name: 'Sea', listingIds: ['1']);
    expect(list.toggled('2').listingIds, ['2', '1']);
    expect(list.toggled('1').listingIds, isEmpty);
  });

  test(
    'instant answers come from the listing, the rest waits for a person',
    () {
      expect(instantAnswer(home(), 'Is there wifi?'), contains('included'));
      expect(instantAnswer(home(), 'Is there a pool?'), contains('not have'));
      expect(instantAnswer(home(), 'Can I check in early?'), contains('15:00'));
      expect(instantAnswer(home(), 'Do you like jazz?'), isNull);
    },
  );

  test('notices cover access, balance, refund and reviews', () {
    List<NoticeKind> kinds(Booking b, DateTime now) => [
      for (final n in noticesFor(
        bookings: [b],
        listings: [home()],
        conversations: const [],
        reviews: const [],
        now: now,
      ))
        n.kind,
    ];
    expect(kinds(stay(), DateTime(2026, 4, 2)), isEmpty);
    expect(kinds(stay(), DateTime(2026, 5)), [NoticeKind.arrival]);
    expect(
      kinds(stay(paidCents: 1), DateTime(2026, 5)),
      contains(NoticeKind.balance),
    );
    expect(kinds(stay(), DateTime(2026, 5, 19)), [
      NoticeKind.access,
      NoticeKind.refund,
    ]);
    expect(kinds(stay(), DateTime(2026, 5, 25)), [NoticeKind.review]);
    expect(
      kinds(stay().copyWith(refundCents: 5), DateTime(2026, 5, 19)),
      isEmpty,
    );
  });
}
