import 'package:ridewave/core/core.dart';

import 'place.dart';
import 'pricing.dart';

/// A ride booked for later.
class Reservation extends Entity {
  const Reservation({
    required this.id,
    required this.pickup,
    required this.destination,
    required this.type,
    required this.at,
    required this.paymentId,
    this.note = '',
  });

  @override
  final String id;
  final Place pickup;
  final Place destination;
  final RideType type;
  final DateTime at;
  final String paymentId;
  final String note;

  double get km => pickup.distanceTo(destination);
  Fare get fare => Fare.quote(type: type, km: km, at: at);

  /// Free until an hour before pickup, then $5.
  int cancellationFee(DateTime now) =>
      at.difference(now) >= const Duration(hours: 1) ? 0 : lateFeeCents;

  static const lateFeeCents = 500;
  static const minimumNotice = Duration(minutes: 30);
  static const horizon = Duration(days: 30);
  static const spacing = Duration(minutes: 45);

  /// Explains why [at] cannot be booked, or returns null when it can.
  static String? validate(
    DateTime at, {
    required DateTime now,
    required Iterable<Reservation> existing,
    String? ignoreId,
  }) {
    if (at.isBefore(now.add(minimumNotice))) {
      return 'Book at least 30 minutes ahead';
    }
    if (at.isAfter(now.add(horizon))) return 'Book up to 30 days ahead';
    for (final other in existing) {
      if (other.id != ignoreId &&
          other.at.isAfter(now) &&
          other.at.difference(at).abs() < spacing) {
        return 'Too close to your ${Fmt.time(other.at)} ride '
            'to ${other.destination.name}';
      }
    }
    return null;
  }

  @override
  List<Object?> get props => [
    id,
    pickup,
    destination,
    type,
    at,
    paymentId,
    note,
  ];
}
