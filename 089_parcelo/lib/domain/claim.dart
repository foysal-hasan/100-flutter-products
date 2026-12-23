import 'package:parcelo/core/core.dart';

import 'shipment.dart';

enum ClaimKind {
  lost('Never arrived'),
  damaged('Arrived damaged'),
  late('Arrived too late');

  const ClaimKind(this.label);

  final String label;
}

enum ClaimStatus {
  submitted('Submitted'),
  reviewing('In review'),
  approved('Approved'),
  declined('Declined');

  const ClaimStatus(this.label);

  final String label;

  bool get isOpen => this == submitted || this == reviewing;
}

class Claim extends Entity {
  const Claim({
    required this.id,
    required this.shipmentId,
    required this.kind,
    required this.amountCents,
    required this.description,
    required this.status,
    required this.createdAt,
    this.answer = '',
  });

  @override
  final String id;
  final String shipmentId;
  final ClaimKind kind;
  final int amountCents;
  final String description;
  final ClaimStatus status;
  final DateTime createdAt;

  /// Carrier's reply once decided.
  final String answer;

  @override
  List<Object?> get props => [
    id,
    shipmentId,
    kind,
    amountCents,
    description,
    status,
    createdAt,
    answer,
  ];
}

/// Why [kind] cannot be claimed for [shipment], or null when it can.
///
/// Lost: a week after the due date. Damaged: within 14 days of delivery. Late:
/// delivered at least three days after it was due, within 30 days.
String? claimProblem(
  ClaimKind kind,
  Shipment shipment,
  DateTime now, {
  Iterable<Claim> existing = const [],
}) {
  final hasClaim = existing.any(
    (c) => c.shipmentId == shipment.id && c.status != ClaimStatus.declined,
  );
  if (hasClaim) return 'This parcel already has a claim.';
  final sinceArrival = shipment.isDelivered
      ? now.difference(shipment.finishedAt!).inDays
      : null;
  switch (kind) {
    case ClaimKind.lost:
      if (sinceArrival != null) return 'This parcel was delivered.';
      final left = 7 - shipment.daysLate(now);
      if (left <= 0) return null;
      final from = DateTime(
        shipment.eta.year,
        shipment.eta.month,
        shipment.eta.day + 7,
      );
      return 'You can report it lost from ${Fmt.dayMonth(from)}.';
    case ClaimKind.damaged:
      if (sinceArrival == null) return 'It has not been delivered yet.';
      return sinceArrival > 14 ? 'The 14 days to report have passed.' : null;
    case ClaimKind.late:
      if (sinceArrival == null) return 'It has not been delivered yet.';
      if (shipment.daysLate(now) < 3) {
        return 'Delays count from three days after the due date.';
      }
      return sinceArrival > 30 ? 'The 30 days to report have passed.' : null;
  }
}

/// Late parcels return the postage; other claims are capped by declared value.
int maxClaimCents(ClaimKind kind, Shipment shipment) => switch (kind) {
  ClaimKind.late => shipment.shippingCents > 0 ? shipment.shippingCents : 500,
  _ => shipment.valueCents,
};
