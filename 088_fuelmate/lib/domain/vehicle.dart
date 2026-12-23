import 'package:fuelmate/core/core.dart';

enum FuelType {
  petrol('Petrol', 2.31),
  diesel('Diesel', 2.68),
  hybrid('Hybrid', 2.31),
  electric('Electric', 0);

  const FuelType(this.label, this.co2PerLitre);

  final String label;

  /// Kilograms of tailpipe CO2 per litre burned.
  final double co2PerLitre;

  bool get isElectric => this == FuelType.electric;
}

enum BodyStyle {
  hatchback('Hatchback'),
  estate('Estate or SUV'),
  van('Van'),
  motorcycle('Motorcycle');

  const BodyStyle(this.label);

  final String label;
}

class Vehicle extends Entity {
  const Vehicle({
    required this.id,
    required this.name,
    required this.plate,
    required this.model,
    required this.year,
    required this.startOdometer,
    required this.capacity,
    this.fuel = FuelType.petrol,
    this.body = BodyStyle.hatchback,
    this.colorValue = 0xFFDC2626,
  });

  @override
  final String id;
  final String name;
  final String plate;
  final String model;
  final int year;

  /// Odometer in km when tracking began.
  final int startOdometer;

  /// Tank size in litres, or battery size in kWh.
  final double capacity;
  final FuelType fuel;
  final BodyStyle body;
  final int colorValue;

  @override
  List<Object?> get props => [
    id,
    name,
    plate,
    model,
    year,
    startOdometer,
    capacity,
    fuel,
    body,
    colorValue,
  ];
}

enum DocumentKind {
  insurance('Insurance'),
  inspection('Inspection'),
  registration('Registration'),
  roadside('Roadside cover'),
  licence('Driving licence');

  const DocumentKind(this.label);

  final String label;
}

/// A paper that expires. Only its details are stored, not a scan.
class VehicleDocument extends Entity {
  const VehicleDocument({
    required this.id,
    required this.vehicleId,
    required this.kind,
    required this.number,
    required this.issuer,
    required this.expiresOn,
  });

  @override
  final String id;
  final String vehicleId;
  final DocumentKind kind;
  final String number;
  final String issuer;

  /// Last valid day.
  final DateTime expiresOn;

  /// Zero on the last valid day, negative afterwards.
  int daysLeft(DateTime now) => DateTime.utc(
    expiresOn.year,
    expiresOn.month,
    expiresOn.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;

  @override
  List<Object?> get props => [id, vehicleId, kind, number, issuer, expiresOn];
}
