import 'package:packlight/core/core.dart';

enum LuggageKind {
  personal('Personal item', 5000, 600),
  carryOn('Carry-on', 8000, 2300),
  checked('Checked bag', 23000, 3400);

  const LuggageKind(this.label, this.usualLimit, this.usualTare);

  final String label;

  /// Typical allowance and empty weight in grams.
  final int usualLimit;
  final int usualTare;

  bool get isCabin => this != LuggageKind.checked;
}

class Luggage extends Equatable {
  const Luggage({
    required this.id,
    required this.name,
    required this.kind,
    required this.limitGrams,
    this.tareGrams = 0,
    this.measuredGrams,
  });

  final String id;
  final String name;
  final LuggageKind kind;
  final int limitGrams;

  /// Weight of the empty bag.
  final int tareGrams;

  /// Last reading from a real scale, bag included.
  final int? measuredGrams;

  Luggage copyWith({
    String? name,
    LuggageKind? kind,
    int? limitGrams,
    int? tareGrams,
    int? measuredGrams,
  }) => Luggage(
    id: id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    limitGrams: limitGrams ?? this.limitGrams,
    tareGrams: tareGrams ?? this.tareGrams,
    measuredGrams: measuredGrams ?? this.measuredGrams,
  );

  @override
  List<Object?> get props => [
    id, name, kind, limitGrams, tareGrams, measuredGrams, //
  ];
}

/// Published limits of the airlines in the picker.
class AirlineLimits {
  const AirlineLimits(
    this.airline,
    this.fare,
    this.cabinGrams,
    this.checkedGrams,
  );

  final String airline;
  final String fare;
  final int cabinGrams;

  /// Zero when no checked bag is included.
  final int checkedGrams;

  int limitFor(LuggageKind kind) => switch (kind) {
    LuggageKind.personal => 5000,
    LuggageKind.carryOn => cabinGrams,
    LuggageKind.checked => checkedGrams,
  };

  static const all = [
    AirlineLimits('Meridian Air', 'Economy', 7000, 23000),
    AirlineLimits('Meridian Air', 'Business', 14000, 32000),
    AirlineLimits('Coral Wings', 'Light', 8000, 0),
    AirlineLimits('Coral Wings', 'Standard', 8000, 20000),
    AirlineLimits('Nordlys', 'Economy', 10000, 23000),
    AirlineLimits('Aerovia', 'Hand luggage', 5000, 0),
    AirlineLimits('Aerovia', 'Classic', 10000, 25000),
    AirlineLimits('Juniper Jet', 'Basic', 10000, 15000),
  ];
}
