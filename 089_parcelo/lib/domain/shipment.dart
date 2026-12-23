import 'package:parcelo/core/core.dart';

import 'carrier.dart';

enum ShipmentStatus {
  registered('Label created', 0),
  pickedUp('Picked up', 0.2),
  inTransit('In transit', 0.5),
  customs('Held by customs', 0.5),
  outForDelivery('Out for delivery', 0.82),
  attempted('Delivery missed', 0.82),
  atPickup('Ready to collect', 0.95),
  delivered('Delivered', 1),
  returned('Returned to sender', 1);

  const ShipmentStatus(this.label, this.progress);

  final String label;

  /// Share of the journey completed.
  final double progress;

  bool get isFinal => this == delivered || this == returned;

  /// Waiting for the recipient to act.
  bool get needsAction => this == attempted || this == atPickup;
}

class TrackingEvent extends Equatable {
  const TrackingEvent({
    required this.status,
    required this.place,
    required this.time,
    this.detail = '',
  });

  final ShipmentStatus status;
  final String place;
  final DateTime time;
  final String detail;

  @override
  List<Object?> get props => [status, place, time, detail];
}

enum DropOff {
  door('Hand it to me'),
  safePlace('Leave in a safe place'),
  neighbour('Give it to a neighbour'),
  pickupPoint('Send to a pickup point');

  const DropOff(this.label);

  final String label;
}

class Shipment extends Entity {
  const Shipment({
    required this.id,
    required this.title,
    required this.carrier,
    required this.code,
    required this.party,
    required this.origin,
    required this.destination,
    required this.eta,
    required this.events,
    this.isOutgoing = false,
    this.valueCents = 0,
    this.shippingCents = 0,
    this.dropOff = DropOff.door,
    this.dropOffNote = '',
    this.notes = '',
    this.isArchived = false,
  });

  /// Days a pickup point keeps a parcel.
  static const pickupDays = 7;

  @override
  final String id;
  final String title;
  final Carrier carrier;
  final String code;

  /// Sender of an incoming parcel, or recipient of an outgoing one.
  final String party;
  final String origin;
  final String destination;
  final DateTime eta;

  /// Oldest first; never empty.
  final List<TrackingEvent> events;
  final bool isOutgoing;

  /// Declared value, the ceiling of any claim.
  final int valueCents;

  /// Postage paid for outgoing parcels.
  final int shippingCents;
  final DropOff dropOff;

  /// Safe place, neighbour or pickup point.
  final String dropOffNote;
  final String notes;
  final bool isArchived;

  ShipmentStatus get status => events.last.status;
  bool get isFinished => status.isFinal;
  bool get isDelivered => status == ShipmentStatus.delivered;

  DateTime? get finishedAt => isFinished ? events.last.time : null;

  /// Compares days: a parcel is late from the day after it was due.
  bool isLate(DateTime now) =>
      status != ShipmentStatus.atPickup &&
      (finishedAt ?? now).dateOnly.isAfter(eta.dateOnly);

  int daysLate(DateTime now) =>
      (finishedAt ?? now).dateOnly.difference(eta.dateOnly).inDays;

  /// Last day to collect, while waiting at a pickup point.
  DateTime? get collectBy => status == ShipmentStatus.atPickup
      ? events.last.time.add(const Duration(days: pickupDays)).dateOnly
      : null;

  Duration? get transitTime =>
      isDelivered ? events.last.time.difference(events.first.time) : null;

  /// The recipient can redirect a parcel until the driver has it.
  bool get canChangeDropOff =>
      !isOutgoing &&
      switch (status) {
        ShipmentStatus.registered ||
        ShipmentStatus.pickedUp ||
        ShipmentStatus.inTransit ||
        ShipmentStatus.customs ||
        ShipmentStatus.attempted => true,
        _ => false,
      };

  /// Finished parcels leave the main list after [autoArchiveDays].
  bool isArchivedAt(DateTime now, int? autoArchiveDays) =>
      isArchived ||
      autoArchiveDays != null &&
          isFinished &&
          now.difference(finishedAt!).inDays >= autoArchiveDays;

  /// Adds the next carrier scan. Finished parcels are unchanged.
  Shipment advance(DateTime now) {
    final isPickup = dropOff == DropOff.pickupPoint;
    final next = switch (status) {
      ShipmentStatus.registered => ShipmentStatus.pickedUp,
      ShipmentStatus.pickedUp ||
      ShipmentStatus.customs => ShipmentStatus.inTransit,
      ShipmentStatus.inTransit || ShipmentStatus.attempted =>
        isPickup ? ShipmentStatus.atPickup : ShipmentStatus.outForDelivery,
      ShipmentStatus.outForDelivery ||
      ShipmentStatus.atPickup => ShipmentStatus.delivered,
      ShipmentStatus.delivered || ShipmentStatus.returned => null,
    };
    if (next == null) return this;
    return record(
      TrackingEvent(
        status: next,
        place: switch (next) {
          ShipmentStatus.pickedUp => origin,
          ShipmentStatus.inTransit => 'Stonebridge hub',
          _ => destination,
        },
        time: now,
        detail: switch (next) {
          ShipmentStatus.atPickup => dropOffNote,
          ShipmentStatus.delivered when status == ShipmentStatus.atPickup =>
            'Collected at $dropOffNote',
          ShipmentStatus.delivered when dropOff == DropOff.safePlace =>
            'Left: $dropOffNote',
          ShipmentStatus.delivered when dropOff == DropOff.neighbour =>
            'With $dropOffNote',
          _ => '',
        },
      ),
    );
  }

  /// Applies new instructions. After a missed delivery the parcel goes back on
  /// its way for [eta].
  Shipment redirect({
    required DropOff dropOff,
    required String note,
    required DateTime eta,
    required DateTime now,
  }) {
    final changed = copyWith(dropOff: dropOff, dropOffNote: note, eta: eta);
    if (status != ShipmentStatus.attempted) return changed;
    return changed.record(
      TrackingEvent(
        status: ShipmentStatus.inTransit,
        place: destination,
        time: now,
        detail: 'New delivery planned for ${Fmt.weekday(eta)}',
      ),
    );
  }

  Shipment record(TrackingEvent event) => copyWith(events: [...events, event]);

  Shipment copyWith({
    String? title,
    String? party,
    int? valueCents,
    String? notes,
    DateTime? eta,
    List<TrackingEvent>? events,
    DropOff? dropOff,
    String? dropOffNote,
    bool? isArchived,
  }) => Shipment(
    id: id,
    title: title ?? this.title,
    carrier: carrier,
    code: code,
    party: party ?? this.party,
    origin: origin,
    destination: destination,
    eta: eta ?? this.eta,
    events: events ?? this.events,
    isOutgoing: isOutgoing,
    valueCents: valueCents ?? this.valueCents,
    shippingCents: shippingCents,
    dropOff: dropOff ?? this.dropOff,
    dropOffNote: dropOffNote ?? this.dropOffNote,
    notes: notes ?? this.notes,
    isArchived: isArchived ?? this.isArchived,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    carrier,
    code,
    party,
    origin,
    destination,
    eta,
    events,
    isOutgoing,
    valueCents,
    shippingCents,
    dropOff,
    dropOffNote,
    notes,
    isArchived,
  ];
}
