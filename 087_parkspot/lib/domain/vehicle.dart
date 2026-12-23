import 'package:parkspot/core/core.dart';

enum VehicleKind {
  car('Car'),
  estate('Estate or SUV'),
  van('Van'),
  motorcycle('Motorcycle');

  const VehicleKind(this.label);

  final String label;
}

class Vehicle extends Entity {
  const Vehicle({
    required this.id,
    required this.name,
    required this.plate,
    this.kind = VehicleKind.car,
    this.colorValue = 0xFF2563EB,
    this.isElectric = false,
    this.hasBadge = false,
    this.isDefault = false,
  });

  @override
  final String id;
  final String name;
  final String plate;
  final VehicleKind kind;
  final int colorValue;
  final bool isElectric;

  /// Holds an accessibility badge.
  final bool hasBadge;
  final bool isDefault;

  Vehicle asDefault(bool isDefault) => Vehicle(
    id: id,
    name: name,
    plate: plate,
    kind: kind,
    colorValue: colorValue,
    isElectric: isElectric,
    hasBadge: hasBadge,
    isDefault: isDefault,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    plate,
    kind,
    colorValue,
    isElectric,
    hasBadge,
    isDefault,
  ];
}

/// Uppercase with single spaces, so `klm  4821` and `KLM 4821` match.
String normalisePlate(String plate) =>
    plate.trim().toUpperCase().replaceAll(RegExp(r'\s+'), ' ');

/// Validation message for a plate, or null. [others] must not include the
/// vehicle being edited.
String? plateError(String? input, Iterable<Vehicle> others) {
  final plate = normalisePlate(input ?? '');
  final compact = plate.replaceAll(RegExp('[ -]'), '');
  if (compact.length < 3 || !RegExp(r'^[A-Z0-9]+$').hasMatch(compact)) {
    return 'Use 3 or more letters and digits';
  }
  return others.any((v) => v.plate == plate) ? 'Already in your garage' : null;
}
