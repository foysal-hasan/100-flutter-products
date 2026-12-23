import 'package:fleetview/core/core.dart';

import 'driver.dart';
import 'geo.dart';
import 'vehicle.dart';

enum TripStatus {
  planned('Planned', Color(0xFF0284C7)),
  driving('On the road', Color(0xFF16A34A)),
  delivered('Delivered', Color(0xFF64748B)),
  cancelled('Cancelled', Color(0xFF9F1239));

  const TripStatus(this.label, this.color);

  final String label;
  final Color color;
}

class Trip extends Entity {
  const Trip({
    required this.id,
    required this.vehicleId,
    required this.driverId,
    required this.fromId,
    required this.toId,
    required this.departAt,
    required this.cargo,
    this.weightKg = 0,
    this.status = TripStatus.planned,
    this.startedAt,
    this.deliveredAt,
    this.receivedBy = '',
  });

  /// Trip number.
  @override
  final String id;
  final String vehicleId;
  final String driverId;
  final String fromId;
  final String toId;
  final DateTime departAt;
  final String cargo;
  final int weightKg;
  final TripStatus status;
  final DateTime? startedAt;
  final DateTime? deliveredAt;

  /// Who signed for the goods.
  final String receivedBy;

  List<Point> get path => route(place(fromId), place(toId));
  double get km => routeKm(path);
  Duration get driving => drivingTime(km);
  DateTime get arriveAt => deliveredAt ?? (startedAt ?? departAt).add(driving);

  bool get isOpen =>
      status == TripStatus.planned || status == TripStatus.driving;

  double progress(DateTime now) => switch (status) {
    TripStatus.planned || TripStatus.cancelled => 0,
    TripStatus.delivered => 1,
    TripStatus.driving =>
      (now.difference(startedAt!).inSeconds / driving.inSeconds).clamp(
        0.0,
        1.0,
      ),
  };

  /// Not started 15 minutes after departure, or past arrival without delivery.
  bool isLate(DateTime now) => switch (status) {
    TripStatus.planned => now.isAfter(
      departAt.add(const Duration(minutes: 15)),
    ),
    TripStatus.driving => now.isAfter(
      arriveAt.add(const Duration(minutes: 15)),
    ),
    _ => false,
  };

  Trip copyWith({
    String? vehicleId,
    String? driverId,
    String? fromId,
    String? toId,
    DateTime? departAt,
    String? cargo,
    int? weightKg,
    TripStatus? status,
    DateTime? startedAt,
    DateTime? deliveredAt,
    String? receivedBy,
  }) => Trip(
    id: id,
    vehicleId: vehicleId ?? this.vehicleId,
    driverId: driverId ?? this.driverId,
    fromId: fromId ?? this.fromId,
    toId: toId ?? this.toId,
    departAt: departAt ?? this.departAt,
    cargo: cargo ?? this.cargo,
    weightKg: weightKg ?? this.weightKg,
    status: status ?? this.status,
    startedAt: startedAt ?? this.startedAt,
    deliveredAt: deliveredAt ?? this.deliveredAt,
    receivedBy: receivedBy ?? this.receivedBy,
  );

  @override
  List<Object?> get props => [
    id,
    vehicleId,
    driverId,
    fromId,
    toId,
    departAt,
    cargo,
    weightKg,
    status,
    startedAt,
    deliveredAt,
    receivedBy,
  ];
}

/// Everything that stops [trip] from being dispatched; empty when it is fine.
List<String> tripProblems(
  Trip trip, {
  required Vehicle vehicle,
  required Driver driver,
  required List<Trip> trips,
  required int maxDrivingHours,
}) {
  final others = trips.where((t) => t.id != trip.id && t.isOpen).toList();
  bool overlaps(Trip t) =>
      t.departAt.isBefore(trip.arriveAt) && t.arriveAt.isAfter(trip.departAt);
  final expired = [
    for (final MapEntry(:key, :value) in vehicle.papers.entries)
      if (expiryLevel(value, trip.departAt) == DueLevel.overdue) key.label,
  ];
  final minutes = [trip, ...others]
      .where(
        (t) => t.driverId == driver.id && t.departAt.isSameDay(trip.departAt),
      )
      .fold(0, (sum, t) => sum + t.driving.inMinutes);
  return [
    if (trip.fromId == trip.toId) 'Start and destination are the same.',
    if (vehicle.inWorkshop) '${vehicle.name} is in the workshop.',
    if (trip.weightKg > vehicle.payloadKg)
      'Load is ${Fmt.number(trip.weightKg - vehicle.payloadKg)} kg over the '
          'limit of ${vehicle.name}.',
    if (expired.isNotEmpty)
      '${vehicle.name}: ${expired.join(' and ').toLowerCase()} expired.',
    if (others.any((t) => t.vehicleId == vehicle.id && overlaps(t)))
      '${vehicle.name} is on another trip at that time.',
    if (!driver.licences.contains(vehicle.kind.licence))
      '${driver.name} has no class ${vehicle.kind.licence} licence.',
    if (expiryLevel(driver.licenceUntil, trip.departAt) == DueLevel.overdue)
      'The licence of ${driver.name} has expired.',
    if (driver.onLeave) '${driver.name} is on leave.',
    if (others.any((t) => t.driverId == driver.id && overlaps(t)))
      '${driver.name} is on another trip at that time.',
    if (minutes > maxDrivingHours * 60)
      '${driver.name} would drive ${(minutes / 60).toStringAsFixed(1)} h that '
          'day. The limit is $maxDrivingHours h.',
  ];
}

/// The trip a vehicle is driving now.
Trip? activeTrip(String vehicleId, List<Trip> trips) => trips
    .where((t) => t.vehicleId == vehicleId && t.status == TripStatus.driving)
    .firstOrNull;

VehicleState vehicleState(Vehicle v, List<Trip> trips) => v.inWorkshop
    ? VehicleState.workshop
    : activeTrip(v.id, trips) == null
    ? VehicleState.parked
    : VehicleState.moving;

Point vehiclePosition(Vehicle v, List<Trip> trips, DateTime now) {
  final trip = activeTrip(v.id, trips);
  return trip == null
      ? place(v.placeId).at
      : pointAlong(trip.path, trip.progress(now));
}

String nextNumber(Iterable<String> ids, {int from = 1000}) =>
    '${ids.fold(from, (max, id) {
          final n = int.tryParse(id) ?? 0;
          return n > max ? n : max;
        }) + 1}';
