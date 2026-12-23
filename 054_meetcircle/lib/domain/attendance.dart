import 'meetup.dart';

/// Seat, waitlist and sign-up rules. Each method returns the event unchanged
/// when the action is not allowed.
extension Attendance on Meetup {
  /// Answers for [memberId]. Without room for the whole party the answer
  /// becomes a place on the waitlist.
  Meetup answer(
    String memberId, {
    required DateTime now,
    int guests = 0,
    bool isMaybe = false,
  }) {
    if (!acceptsRsvps(now) || memberId == hostId) return this;
    final party = 1 + guests.clamp(0, Rsvp.maxGuests);
    final others = rsvps.where((r) => r.memberId != memberId).toList();
    final free = copyWith(rsvps: others).spotsLeft;
    final before = rsvpOf(memberId);
    final status = isMaybe
        ? RsvpStatus.maybe
        : free >= party
        ? RsvpStatus.going
        : RsvpStatus.waitlist;
    final next = Rsvp(
      memberId: memberId,
      status: status,
      guests: party - 1,
      // Staying in line keeps the place in line.
      at: before?.status == status ? before!.at : now,
      promotedAt: status == RsvpStatus.going ? before?.promotedAt : null,
    );
    return copyWith(
      rsvps: [
        if (before?.status == status)
          for (final r in rsvps) r.memberId == memberId ? next : r
        else ...[...others, next],
      ],
    ).promote(now);
  }

  /// Removes an answer, frees claimed items and offers the seats to the line.
  Meetup withdraw(String memberId, DateTime now) {
    if (memberId == hostId || rsvpOf(memberId) == null || isPast(now)) {
      return this;
    }
    return copyWith(
      rsvps: rsvps.where((r) => r.memberId != memberId).toList(),
      items: [
        for (final item in items)
          item.claimedBy == memberId
              ? BringItem(id: item.id, label: item.label)
              : item,
      ],
    ).promote(now);
  }

  /// Moves people off the waitlist in order. A party that does not fit is
  /// skipped so that a smaller one behind it can take the seats.
  Meetup promote(DateTime now) {
    if (isCancelled || isPast(now)) return this;
    var free = spotsLeft;
    final next = <Rsvp>[];
    var changed = false;
    for (final r in rsvps) {
      if (r.status == RsvpStatus.waitlist && r.party <= free) {
        free -= r.party;
        changed = true;
        next.add(r.copyWith(status: RsvpStatus.going, promotedAt: now));
      } else {
        next.add(r);
      }
    }
    return changed ? copyWith(rsvps: next) : this;
  }

  Meetup toggleCheckIn(String memberId, DateTime now) =>
      !canCheckIn(now) || rsvpOf(memberId)?.status != RsvpStatus.going
      ? this
      : copyWith(
          rsvps: [
            for (final r in rsvps)
              r.memberId == memberId
                  ? r.copyWith(isCheckedIn: !r.isCheckedIn)
                  : r,
          ],
        );

  /// Signs up for an item, or gives it back. Only people who are going can.
  Meetup toggleClaim(String itemId, String memberId) =>
      rsvpOf(memberId)?.status != RsvpStatus.going
      ? this
      : copyWith(
          items: [
            for (final item in items)
              item.id != itemId ||
                      (item.claimedBy != null && item.claimedBy != memberId)
                  ? item
                  : BringItem(
                      id: item.id,
                      label: item.label,
                      claimedBy: item.claimedBy == null ? memberId : null,
                    ),
          ],
        );

  Meetup review(Review review) => canReview(review.by, review.at)
      ? copyWith(reviews: [...reviews, review])
      : this;
}

/// Other events in [events] that [memberId] attends at the same time.
List<Meetup> clashes(Meetup event, Iterable<Meetup> events, String memberId) =>
    [
      for (final other in events)
        if (other.id != event.id &&
            !other.isCancelled &&
            other.rsvpOf(memberId)?.status == RsvpStatus.going &&
            other.overlaps(event))
          other,
    ];

/// Explains why an event cannot be published, or null when it can.
String? validateSchedule({
  required DateTime startsAt,
  required DateTime endsAt,
  required DateTime now,
  int closesHoursBefore = 0,
}) {
  if (!startsAt.isAfter(now)) return 'The start has to be in the future';
  if (!endsAt.isAfter(startsAt)) return 'The end has to be after the start';
  if (endsAt.difference(startsAt) > const Duration(hours: 24)) {
    return 'An event can last up to 24 hours';
  }
  if (!startsAt.subtract(Duration(hours: closesHoursBefore)).isAfter(now)) {
    return 'Answers would already be closed';
  }
  return null;
}
