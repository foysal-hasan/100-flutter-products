import 'package:fleetview/core/core.dart';

enum VehicleKind {
  truck('Truck', 'C', Icons.local_shipping_rounded),
  van('Van', 'B', Icons.airport_shuttle_rounded),
  reefer('Reefer', 'C', Icons.ac_unit_rounded),
  flatbed('Flatbed', 'C', Icons.rv_hookup_rounded),
  shuttle('Shuttle', 'D', Icons.directions_bus_rounded);

  const VehicleKind(this.label, this.licence, this.icon);

  final String label;

  /// Licence class a driver needs.
  final String licence;
  final IconData icon;
}

/// Where a vehicle is in its day. Moving comes from its trips.
enum VehicleState {
  moving('Moving', Color(0xFF16A34A)),
  parked('Parked', Color(0xFFD97706)),
  workshop('Workshop', Color(0xFFDC2626));

  const VehicleState(this.label, this.color);

  final String label;
  final Color color;
}

enum Paper {
  insurance('Insurance'),
  inspection('Road test'),
  permit('Transport permit');

  const Paper(this.label);

  final String label;
}

enum DueLevel { fine, soon, overdue }

class Vehicle extends Entity {
  const Vehicle({
    required this.id,
    required this.name,
    required this.plate,
    required this.kind,
    required this.odometer,
    required this.servicedKm,
    required this.servicedAt,
    required this.papers,
    this.driverId = '',
    this.placeId = 'depot',
    this.inWorkshop = false,
    this.fuel = 1,
    this.tank = 90,
    this.payloadKg = 1200,
    this.serviceKm = 15000,
    this.serviceMonths = 12,
  });

  @override
  final String id;
  final String name;
  final String plate;
  final VehicleKind kind;

  /// Usual driver; empty when none is assigned.
  final String driverId;

  /// Last known place while it is not on a trip.
  final String placeId;
  final bool inWorkshop;
  final int odometer;
  final int servicedKm;
  final DateTime servicedAt;

  /// Service is due after this distance or time, whichever comes first.
  final int serviceKm;
  final int serviceMonths;

  /// Tank level from 0 to 1.
  final double fuel;
  final int tank;
  final int payloadKg;

  /// Expiry date of each document.
  final Map<Paper, DateTime> papers;

  int get kmToService => servicedKm + serviceKm - odometer;

  DateTime get serviceBy => DateTime(
    servicedAt.year,
    servicedAt.month + serviceMonths,
    servicedAt.day,
  );

  int daysToService(DateTime now) =>
      serviceBy.dateOnly.difference(now.dateOnly).inDays;

  DueLevel serviceLevel(DateTime now) {
    final days = daysToService(now);
    if (kmToService < 0 || days < 0) return DueLevel.overdue;
    return kmToService <= 1000 || days <= 14 ? DueLevel.soon : DueLevel.fine;
  }

  /// Share of the service interval already used, by km or time.
  double serviceUsed(DateTime now) {
    final byKm = 1 - kmToService / serviceKm;
    final byTime = 1 - daysToService(now) / (serviceMonths * 30.4);
    return (byKm > byTime ? byKm : byTime).clamp(0.0, 1.0);
  }

  Vehicle copyWith({
    String? name,
    String? plate,
    VehicleKind? kind,
    String? driverId,
    String? placeId,
    bool? inWorkshop,
    int? odometer,
    int? servicedKm,
    DateTime? servicedAt,
    int? serviceKm,
    int? serviceMonths,
    double? fuel,
    int? tank,
    int? payloadKg,
    Map<Paper, DateTime>? papers,
  }) => Vehicle(
    id: id,
    name: name ?? this.name,
    plate: plate ?? this.plate,
    kind: kind ?? this.kind,
    driverId: driverId ?? this.driverId,
    placeId: placeId ?? this.placeId,
    inWorkshop: inWorkshop ?? this.inWorkshop,
    odometer: odometer ?? this.odometer,
    servicedKm: servicedKm ?? this.servicedKm,
    servicedAt: servicedAt ?? this.servicedAt,
    serviceKm: serviceKm ?? this.serviceKm,
    serviceMonths: serviceMonths ?? this.serviceMonths,
    fuel: fuel ?? this.fuel,
    tank: tank ?? this.tank,
    payloadKg: payloadKg ?? this.payloadKg,
    papers: papers ?? this.papers,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    plate,
    kind,
    driverId,
    placeId,
    inWorkshop,
    odometer,
    servicedKm,
    servicedAt,
    serviceKm,
    serviceMonths,
    fuel,
    tank,
    payloadKg,
    papers,
  ];
}

/// Documents expire at the end of their day; thirty days before is soon.
DueLevel expiryLevel(DateTime expiry, DateTime now) {
  final days = expiry.dateOnly.difference(now.dateOnly).inDays;
  return days < 0
      ? DueLevel.overdue
      : days <= 30
      ? DueLevel.soon
      : DueLevel.fine;
}
