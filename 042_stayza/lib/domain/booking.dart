import 'package:stayza/core/core.dart';

import 'listing.dart';

enum StayPhase { upcoming, current, past, cancelled }

class Booking extends Entity {
  const Booking({
    required this.id,
    required this.listingId,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
    required this.total,
    this.infants = 0,
    this.pets = 0,
    this.code = '',
    this.promo = '',
    this.bookedAt,
    this.paidCents,
    this.refundCents,
  });

  /// Dates can move until this long before check-in.
  static const changeNotice = Duration(hours: 48);

  /// The balance of a split payment is due this many days before check-in.
  static const balanceDays = 14;

  @override
  final String id;
  final String listingId;

  /// Arrival and departure, including the listing's check-in and check-out hour.
  final DateTime checkIn;
  final DateTime checkOut;

  /// Adults and children.
  final int guests;
  final int infants;
  final int pets;
  final double total;
  final String code;
  final String promo;
  final DateTime? bookedAt;

  /// Paid so far; null means paid in full.
  final int? paidCents;

  /// Set when the stay was cancelled, zero included.
  final int? refundCents;

  DateSpan get span => DateSpan(checkIn.dateOnly, checkOut.dateOnly);
  bool get isCancelled => refundCents != null;
  int get totalCents => (total * 100).round();
  int get dueCents => isCancelled ? 0 : totalCents - (paidCents ?? totalCents);
  DateTime get balanceDue =>
      DateTime(checkIn.year, checkIn.month, checkIn.day - balanceDays);

  bool overlaps(DateTime from, DateTime to) =>
      !isCancelled && span.overlaps(DateSpan(from.dateOnly, to.dateOnly));

  StayPhase phase(DateTime now) => isCancelled
      ? StayPhase.cancelled
      : now.isBefore(checkIn)
      ? StayPhase.upcoming
      : now.isBefore(checkOut)
      ? StayPhase.current
      : StayPhase.past;

  bool canChange(DateTime now) =>
      !isCancelled && !now.isAfter(checkIn.subtract(changeNotice));

  /// Door code and address details unlock two days before arrival.
  bool showsAccess(DateTime now) =>
      phase(now) == StayPhase.current ||
      (phase(now) == StayPhase.upcoming &&
          !now.isBefore(checkIn.subtract(const Duration(days: 2))));

  /// Four digits derived from the booking, as a smart lock would receive them.
  String get doorCode =>
      '${1000 + code.codeUnits.fold(7, (h, c) => (h * 31 + c) % 9000)}';

  /// Guests can review for 14 days after they leave.
  bool canReview(DateTime now) =>
      phase(now) == StayPhase.past &&
      now.isBefore(checkOut.add(const Duration(days: 14)));

  /// What cancelling now returns. Never more than what was paid.
  int refundIfCancelled(CancelPolicy policy, DateTime now) {
    final paid = paidCents ?? totalCents;
    final share = policy.refundShare(
      checkIn: checkIn,
      bookedAt: bookedAt ?? checkIn,
      now: now,
    );
    final kept = totalCents - (totalCents * share).round();
    return (paid - kept).clamp(0, paid);
  }

  Booking copyWith({
    DateTime? checkIn,
    DateTime? checkOut,
    double? total,
    int? paidCents,
    int? refundCents,
  }) => Booking(
    id: id,
    listingId: listingId,
    checkIn: checkIn ?? this.checkIn,
    checkOut: checkOut ?? this.checkOut,
    guests: guests,
    infants: infants,
    pets: pets,
    total: total ?? this.total,
    code: code,
    promo: promo,
    bookedAt: bookedAt,
    paidCents: paidCents ?? this.paidCents,
    refundCents: refundCents ?? this.refundCents,
  );

  @override
  List<Object?> get props => [
    id, listingId, checkIn, checkOut, guests, infants, pets, total, code, //
    promo, bookedAt, paidCents, refundCents,
  ];
}

/// Who is travelling. Infants sleep in a cot and do not count towards the limit.
class GuestParty extends Equatable {
  const GuestParty({
    this.adults = 1,
    this.children = 0,
    this.infants = 0,
    this.pets = 0,
  });

  final int adults;
  final int children;
  final int infants;
  final int pets;

  int get count => adults + children;

  /// Why [listing] cannot host this party, or null.
  String? problemFor(Listing listing) {
    if (count > listing.guests) {
      return 'This home sleeps ${listing.guests} at most.';
    }
    if (pets > 0 && !listing.petsAllowed) return 'Pets cannot stay here.';
    return null;
  }

  GuestParty copyWith({int? adults, int? children, int? infants, int? pets}) =>
      GuestParty(
        adults: adults ?? this.adults,
        children: children ?? this.children,
        infants: infants ?? this.infants,
        pets: pets ?? this.pets,
      );

  @override
  List<Object?> get props => [adults, children, infants, pets];
}
