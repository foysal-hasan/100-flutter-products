import 'package:medimate/core/core.dart';

/// Someone whose medication is tracked. The account holder has the id `me`.
class Person extends Entity {
  const Person({
    required this.id,
    required this.name,
    required this.relation,
    required this.color,
  });

  static const selfId = 'me';

  @override
  final String id;
  final String name;
  final String relation;
  final int color;

  bool get isSelf => id == selfId;

  @override
  List<Object?> get props => [id, name, relation, color];
}

enum ContactKind {
  doctor('Doctor'),
  pharmacy('Pharmacy');

  const ContactKind(this.label);

  final String label;
}

class CareContact extends Entity {
  const CareContact({
    required this.id,
    required this.kind,
    required this.name,
    this.specialty = '',
    this.phone = '',
    this.address = '',
  });

  @override
  final String id;
  final ContactKind kind;
  final String name;
  final String specialty;
  final String phone;
  final String address;

  @override
  List<Object?> get props => [id, kind, name, specialty, phone, address];
}

class Visit extends Entity {
  const Visit({
    required this.id,
    required this.personId,
    required this.contactId,
    required this.at,
    required this.purpose,
    this.notes = '',
  });

  @override
  final String id;
  final String personId;
  final String contactId;
  final DateTime at;
  final String purpose;

  /// Questions to ask, or what was said.
  final String notes;

  @override
  List<Object?> get props => [id, personId, contactId, at, purpose, notes];
}

enum MeasureKind {
  bloodPressure('Blood pressure', 'mmHg', 30, 260),
  heartRate('Heart rate', 'bpm', 25, 250),
  glucose('Blood glucose', 'mmol/L', 1, 40, decimals: 1),
  weight('Weight', 'kg', 2, 350, decimals: 1),
  temperature('Temperature', '°C', 30, 45, decimals: 1);

  const MeasureKind(
    this.label,
    this.unit,
    this.min,
    this.max, {
    this.decimals = 0,
  });

  final String label;
  final String unit;

  /// Plausible input range, to catch typing mistakes only.
  final double min;
  final double max;
  final int decimals;

  bool get hasTwoValues => this == bloodPressure;
}

class Measurement extends Entity {
  const Measurement({
    required this.id,
    required this.personId,
    required this.kind,
    required this.value,
    required this.at,
    this.secondValue,
    this.note = '',
  });

  @override
  final String id;
  final String personId;
  final MeasureKind kind;
  final double value;

  /// Diastolic pressure.
  final double? secondValue;
  final DateTime at;
  final String note;

  /// `128/82` or `71.4`.
  String get display => [
    value,
    ?secondValue,
  ].map((v) => v.toStringAsFixed(kind.decimals)).join('/');

  @override
  List<Object?> get props => [id, personId, kind, value, secondValue, at, note];
}

/// Readings of one kind, newest first.
List<Measurement> readingsOf(
  Iterable<Measurement> all,
  MeasureKind kind,
  String personId,
) =>
    all.where((m) => m.kind == kind && m.personId == personId).toList()
      ..sort((a, b) => b.at.compareTo(a.at));
