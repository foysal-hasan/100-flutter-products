import 'package:tablevine/core/core.dart' show Entity;

enum Occasion {
  none('No occasion'),
  birthday('Birthday'),
  anniversary('Anniversary'),
  date('Date night'),
  business('Business'),
  celebration('Celebration');

  const Occasion(this.label);

  final String label;
}

class Booking extends Entity {
  const Booking({
    required this.id,
    required this.reference,
    required this.venueId,
    required this.venueName,
    required this.at,
    required this.minutes,
    required this.party,
    required this.area,
    required this.createdAt,
    this.occasion = Occasion.none,
    this.note = '',
    this.guestIds = const [],
    this.depositPerGuest = 0,
    this.freeCancelHours = 0,
    this.eventId,
    this.eventTitle,
    this.prepaid = 0,
    this.cancelledAt,
    this.fee = 0,
  });

  /// Changes stop this long before arrival; after that guests have to call.
  static const changeCutoff = Duration(hours: 2);

  @override
  final String id;

  /// Shown at the door, for example `TV-4821`.
  final String reference;
  final String venueId;
  final String venueName;
  final DateTime at;

  /// How long the table is held.
  final int minutes;
  final int party;
  final String area;
  final DateTime createdAt;
  final Occasion occasion;
  final String note;

  /// People from the address book who come along.
  final List<String> guestIds;

  /// Terms agreed when booking. Amounts are cents.
  final int depositPerGuest;
  final int freeCancelHours;

  /// Set for ticketed events.
  final String? eventId;
  final String? eventTitle;
  final int prepaid;
  final DateTime? cancelledAt;

  /// Charged for a late cancellation.
  final int fee;

  bool get isCancelled => cancelledAt != null;
  bool get isEvent => eventId != null;
  DateTime get endsAt => at.add(Duration(minutes: minutes));

  bool isUpcoming(DateTime now) => !isCancelled && endsAt.isAfter(now);
  bool isPast(DateTime now) => !isCancelled && !endsAt.isAfter(now);

  /// Last moment to cancel without a fee.
  DateTime get freeUntil => at.subtract(Duration(hours: freeCancelHours));

  /// Events are resold, so their time and party are fixed.
  bool canChangeAt(DateTime now) =>
      !isCancelled && !isEvent && now.isBefore(at.subtract(changeCutoff));

  bool canCancelAt(DateTime now) => !isCancelled && now.isBefore(at);

  /// Cost of cancelling at [now]: the deposit, or half of an event ticket.
  int feeAt(DateTime now) {
    if (!now.isAfter(freeUntil)) return 0;
    return isEvent ? (prepaid / 2).round() : depositPerGuest * party;
  }

  /// Whether both bookings need the guest at the same time.
  bool overlaps(DateTime start, int length) =>
      at.isBefore(start.add(Duration(minutes: length))) &&
      endsAt.isAfter(start);

  Booking cancel(DateTime now) => _copy(cancelledAt: now, fee: feeAt(now));

  Booking change({
    DateTime? at,
    int? party,
    String? area,
    int? minutes,
    Occasion? occasion,
    String? note,
    List<String>? guestIds,
  }) => _copy(
    at: at,
    party: party,
    area: area,
    minutes: minutes,
    occasion: occasion,
    note: note,
    guestIds: guestIds,
  );

  Booking _copy({
    DateTime? at,
    int? party,
    String? area,
    int? minutes,
    Occasion? occasion,
    String? note,
    List<String>? guestIds,
    DateTime? cancelledAt,
    int? fee,
  }) => Booking(
    id: id,
    reference: reference,
    venueId: venueId,
    venueName: venueName,
    at: at ?? this.at,
    minutes: minutes ?? this.minutes,
    party: party ?? this.party,
    area: area ?? this.area,
    createdAt: createdAt,
    occasion: occasion ?? this.occasion,
    note: note ?? this.note,
    guestIds: guestIds ?? this.guestIds,
    depositPerGuest: depositPerGuest,
    freeCancelHours: freeCancelHours,
    eventId: eventId,
    eventTitle: eventTitle,
    prepaid: prepaid,
    cancelledAt: cancelledAt ?? this.cancelledAt,
    fee: fee ?? this.fee,
  );

  @override
  List<Object?> get props => [
    id,
    reference,
    venueId,
    venueName,
    at,
    minutes,
    party,
    area,
    createdAt,
    occasion,
    note,
    guestIds,
    depositPerGuest,
    freeCancelHours,
    eventId,
    eventTitle,
    prepaid,
    cancelledAt,
    fee,
  ];
}
