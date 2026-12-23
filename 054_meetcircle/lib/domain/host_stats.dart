import 'package:meetcircle/core/core.dart';

import 'meetup.dart';
import 'member.dart';

/// How the signed-in user's own events went.
class HostStats extends Equatable {
  const HostStats._({
    required this.hosted,
    required this.guests,
    required this.fillRate,
    required this.showRate,
    required this.rating,
    required this.reviewCount,
    required this.earnedCents,
  });

  factory HostStats.of(Iterable<Meetup> events, DateTime now) {
    final past = events
        .where((e) => e.isHosting && !e.isCancelled && e.isPast(now))
        .toList();
    var seats = 0;
    var taken = 0;
    var expected = 0;
    var arrived = 0;
    var earned = 0;
    final stars = <int>[];
    for (final e in past) {
      seats += e.capacity;
      taken += e.seatsTaken;
      stars.addAll(e.reviews.map((r) => r.stars));
      for (final r in e.withStatus(RsvpStatus.going)) {
        if (r.memberId == me) continue;
        expected += r.party;
        if (r.isCheckedIn) {
          arrived += r.party;
          earned += r.party * e.priceCents;
        }
      }
    }
    return HostStats._(
      hosted: past.length,
      guests: arrived,
      fillRate: seats == 0 ? 0 : taken / seats,
      showRate: expected == 0 ? 0 : arrived / expected,
      rating: stars.isEmpty
          ? null
          : stars.fold<int>(0, (a, b) => a + b) / stars.length,
      reviewCount: stars.length,
      earnedCents: earned,
    );
  }

  final int hosted;

  /// People who were checked in.
  final int guests;
  final double fillRate;

  /// Share of expected people who were checked in.
  final double showRate;
  final double? rating;
  final int reviewCount;

  /// Collected at the door, in cents.
  final int earnedCents;

  @override
  List<Object?> get props => [
    hosted,
    guests,
    fillRate,
    showRate,
    rating,
    reviewCount,
    earnedCents,
  ];
}
