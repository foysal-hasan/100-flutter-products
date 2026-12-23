import 'package:propertypro/core/core.dart';

import 'property.dart';

enum OfferStatus {
  sent('Waiting for seller', Color(0xFFB45309)),
  countered('Counter-offer', Color(0xFF7C3AED)),
  accepted('Accepted', Color(0xFF15803D)),
  declined('Declined', Color(0xFFDC2626)),
  withdrawn('Withdrawn', Color(0xFF64748B)),
  expired('Expired', Color(0xFF64748B));

  const OfferStatus(this.label, this.color);

  final String label;
  final Color color;
}

enum Condition {
  finance('Mortgage approval'),
  inspection('Home inspection'),
  sale('Sale of current home');

  const Condition(this.label);

  final String label;
}

class Offer extends Entity {
  const Offer({
    required this.id,
    required this.propertyId,
    required this.amount,
    required this.depositPercent,
    required this.closeDays,
    required this.expiresAt,
    this.buyer = '',
    this.isMine = true,
    this.conditions = const {},
    this.counter = 0,
    this.message = '',
    this.savedStatus = OfferStatus.sent,
    this.events = const [],
  });

  /// How long each side has to answer.
  static const answerTime = Duration(hours: 72);

  @override
  final String id;
  final String propertyId;
  final int amount;
  final int depositPercent;
  final int closeDays;
  final DateTime expiresAt;

  /// Name of another buyer; empty for the signed-in one.
  final String buyer;
  final bool isMine;
  final Set<Condition> conditions;

  /// The seller's price while [OfferStatus.countered].
  final int counter;
  final String message;

  /// Status as stored; use [statusAt], which also handles expiry.
  final OfferStatus savedStatus;
  final List<ListingEvent> events;

  bool get _open =>
      savedStatus == OfferStatus.sent || savedStatus == OfferStatus.countered;

  OfferStatus statusAt(DateTime now) =>
      _open && now.isAfter(expiresAt) ? OfferStatus.expired : savedStatus;

  bool isLive(DateTime now) => _open && !now.isAfter(expiresAt);

  Offer copyWith({
    int? amount,
    DateTime? expiresAt,
    int? counter,
    OfferStatus? status,
    List<ListingEvent>? events,
  }) => Offer(
    id: id,
    propertyId: propertyId,
    amount: amount ?? this.amount,
    depositPercent: depositPercent,
    closeDays: closeDays,
    expiresAt: expiresAt ?? this.expiresAt,
    buyer: buyer,
    isMine: isMine,
    conditions: conditions,
    counter: counter ?? this.counter,
    message: message,
    savedStatus: status ?? savedStatus,
    events: events ?? this.events,
  );

  Offer _step(OfferStatus status, DateTime now, String actor, String text) =>
      copyWith(
        status: status,
        expiresAt: now.add(answerTime),
        events: [...events, ListingEvent(now, actor, text)],
      );

  /// Seller asks for a different price.
  Offer counterWith(int price, String actor, DateTime now) => _step(
    OfferStatus.countered,
    now,
    actor,
    'countered with ${dollars(price)}',
  ).copyWith(counter: price);

  /// Buyer raises or changes the amount after a counter.
  Offer revise(int price, String actor, DateTime now) => _step(
    OfferStatus.sent,
    now,
    actor,
    'changed the offer from ${dollars(amount)} to ${dollars(price)}',
  ).copyWith(amount: price, counter: 0);

  Offer close(OfferStatus status, String actor, DateTime now, [String? text]) =>
      _step(
        status,
        now,
        actor,
        text ?? '${status.label.toLowerCase()} the offer',
      );

  @override
  List<Object?> get props => [
    id,
    propertyId,
    amount,
    depositPercent,
    closeDays,
    expiresAt,
    buyer,
    isMine,
    conditions,
    counter,
    message,
    savedStatus,
    events,
  ];
}

/// Why the buyer cannot offer on [home] now, or null.
String? offerProblem(Property home, List<Offer> offers, DateTime now) {
  if (!home.isActive) return 'This home is ${home.status.label.toLowerCase()}';
  if (offers.any((o) => o.isMine && o.propertyId == home.id && o.isLive(now))) {
    return 'You already have an open offer here';
  }
  return null;
}

/// Accepts [offer] at the price on the table. The home goes under offer and
/// every other open offer on it is declined.
({Offer offer, Property home, List<Offer> declined}) acceptOffer(
  Offer offer,
  Property home,
  List<Offer> offers,
  String actor,
  DateTime now,
) {
  final price = offer.savedStatus == OfferStatus.countered
      ? offer.counter
      : offer.amount;
  return (
    offer: offer
        .close(
          OfferStatus.accepted,
          actor,
          now,
          'accepted at ${dollars(price)}',
        )
        .copyWith(amount: price),
    home: home.changeStatus(ListingStatus.underOffer, actor, now),
    declined: [
      for (final o in offers)
        if (o.id != offer.id && o.propertyId == home.id && o.isLive(now))
          o.close(
            OfferStatus.declined,
            actor,
            now,
            'declined because another offer was accepted',
          ),
    ],
  );
}
