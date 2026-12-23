import 'package:meetcircle/core/core.dart';

import 'member.dart';
import 'place.dart';

enum Category {
  music('Music'),
  food('Food'),
  outdoors('Outdoors'),
  tech('Tech'),
  art('Art'),
  games('Games');

  const Category(this.label);

  final String label;
}

enum RsvpStatus { going, maybe, waitlist }

class Rsvp extends Equatable {
  const Rsvp({
    required this.memberId,
    required this.status,
    required this.at,
    this.guests = 0,
    this.isCheckedIn = false,
    this.promotedAt,
  });

  static const maxGuests = 3;

  final String memberId;
  final RsvpStatus status;
  final DateTime at;
  final int guests;
  final bool isCheckedIn;

  /// When a seat opened up and moved this person off the waitlist.
  final DateTime? promotedAt;

  /// People this answer brings, including the member.
  int get party => 1 + guests;

  Rsvp copyWith({
    RsvpStatus? status,
    int? guests,
    bool? isCheckedIn,
    DateTime? promotedAt,
  }) => Rsvp(
    memberId: memberId,
    status: status ?? this.status,
    at: at,
    guests: guests ?? this.guests,
    isCheckedIn: isCheckedIn ?? this.isCheckedIn,
    promotedAt: promotedAt ?? this.promotedAt,
  );

  @override
  List<Object?> get props => [
    memberId,
    status,
    at,
    guests,
    isCheckedIn,
    promotedAt,
  ];
}

/// Something the group needs; one person signs up to bring it.
class BringItem extends Equatable {
  const BringItem({required this.id, required this.label, this.claimedBy});

  final String id;
  final String label;
  final String? claimedBy;

  @override
  List<Object?> get props => [id, label, claimedBy];
}

/// Question, answer or host announcement on an event.
class EventPost extends Equatable {
  const EventPost({
    required this.id,
    required this.authorId,
    required this.text,
    required this.at,
    this.isAnnouncement = false,
  });

  final String id;
  final String authorId;
  final String text;
  final DateTime at;
  final bool isAnnouncement;

  @override
  List<Object?> get props => [id, authorId, text, at, isAnnouncement];
}

class Review extends Equatable {
  const Review({
    required this.by,
    required this.stars,
    required this.at,
    this.text = '',
  });

  final String by;
  final int stars;
  final DateTime at;
  final String text;

  @override
  List<Object?> get props => [by, stars, at, text];
}

class Meetup extends Entity {
  const Meetup({
    required this.id,
    required this.title,
    required this.about,
    required this.category,
    required this.place,
    required this.startsAt,
    required this.endsAt,
    required this.hostId,
    required this.capacity,
    this.circleId,
    this.priceCents = 0,
    this.closesHoursBefore = 0,
    this.rsvps = const [],
    this.items = const [],
    this.posts = const [],
    this.reviews = const [],
    this.cancelReason,
    this.changedAt,
  });

  static const checkInLead = Duration(hours: 1);
  static const reviewWindow = Duration(days: 14);

  @override
  final String id;
  final String title;
  final String about;
  final Category category;
  final Place place;
  final DateTime startsAt;
  final DateTime endsAt;
  final String hostId;

  /// Seats including the host.
  final int capacity;
  final String? circleId;

  /// Per person, paid to the host at the door.
  final int priceCents;

  /// Answers are locked this long before the start.
  final int closesHoursBefore;

  /// In order of arrival, which is also the order of the waitlist.
  final List<Rsvp> rsvps;
  final List<BringItem> items;
  final List<EventPost> posts;
  final List<Review> reviews;

  /// Set when the host called the event off.
  final String? cancelReason;

  /// Last change of time or place after publishing.
  final DateTime? changedAt;

  bool get isHosting => hostId == me;
  bool get isCancelled => cancelReason != null;
  DateTime get closesAt =>
      startsAt.subtract(Duration(hours: closesHoursBefore));

  Rsvp? rsvpOf(String memberId) {
    for (final r in rsvps) {
      if (r.memberId == memberId) return r;
    }
    return null;
  }

  Rsvp? get mine => rsvpOf(me);
  bool get isGoing => mine?.status == RsvpStatus.going;

  List<Rsvp> withStatus(RsvpStatus status) =>
      rsvps.where((r) => r.status == status).toList();

  int get seatsTaken =>
      withStatus(RsvpStatus.going).fold(0, (sum, r) => sum + r.party);
  int get spotsLeft => (capacity - seatsTaken).clamp(0, capacity);
  bool get isFull => spotsLeft == 0;

  /// Place in line from 1, or null when not waiting.
  int? waitlistPosition(String memberId) {
    final line = withStatus(RsvpStatus.waitlist);
    final index = line.indexWhere((r) => r.memberId == memberId);
    return index < 0 ? null : index + 1;
  }

  bool isPast(DateTime now) => !now.isBefore(endsAt);
  bool isLive(DateTime now) => !now.isBefore(startsAt) && now.isBefore(endsAt);
  bool acceptsRsvps(DateTime now) => !isCancelled && now.isBefore(closesAt);

  bool canCheckIn(DateTime now) =>
      !isCancelled &&
      !now.isBefore(startsAt.subtract(checkInLead)) &&
      now.isBefore(endsAt);

  /// People who went may review once, for two weeks.
  bool canReview(String memberId, DateTime now) =>
      !isCancelled &&
      memberId != hostId &&
      isPast(now) &&
      now.difference(endsAt) <= reviewWindow &&
      rsvpOf(memberId)?.status == RsvpStatus.going &&
      reviews.every((r) => r.by != memberId);

  double? get rating => reviews.isEmpty
      ? null
      : reviews.fold<int>(0, (sum, r) => sum + r.stars) / reviews.length;

  bool overlaps(Meetup other) =>
      startsAt.isBefore(other.endsAt) && other.startsAt.isBefore(endsAt);

  Meetup copyWith({
    String? title,
    String? about,
    Category? category,
    Place? place,
    DateTime? startsAt,
    DateTime? endsAt,
    int? capacity,
    String? Function()? circleId,
    int? priceCents,
    int? closesHoursBefore,
    List<Rsvp>? rsvps,
    List<BringItem>? items,
    List<EventPost>? posts,
    List<Review>? reviews,
    String? cancelReason,
    DateTime? changedAt,
  }) => Meetup(
    id: id,
    title: title ?? this.title,
    about: about ?? this.about,
    category: category ?? this.category,
    place: place ?? this.place,
    startsAt: startsAt ?? this.startsAt,
    endsAt: endsAt ?? this.endsAt,
    hostId: hostId,
    capacity: capacity ?? this.capacity,
    circleId: circleId == null ? this.circleId : circleId(),
    priceCents: priceCents ?? this.priceCents,
    closesHoursBefore: closesHoursBefore ?? this.closesHoursBefore,
    rsvps: rsvps ?? this.rsvps,
    items: items ?? this.items,
    posts: posts ?? this.posts,
    reviews: reviews ?? this.reviews,
    cancelReason: cancelReason ?? this.cancelReason,
    changedAt: changedAt ?? this.changedAt,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    about,
    category,
    place,
    startsAt,
    endsAt,
    hostId,
    capacity,
    circleId,
    priceCents,
    closesHoursBefore,
    rsvps,
    items,
    posts,
    reviews,
    cancelReason,
    changedAt,
  ];
}
