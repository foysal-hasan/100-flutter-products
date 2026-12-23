import 'package:medimate/core/core.dart';

enum DoseStatus { taken, skipped }

class DoseLog extends Entity {
  const DoseLog({
    required this.id,
    required this.medicationId,
    required this.day,
    required this.minutes,
    required this.status,
    required this.at,
    required this.quantity,
    this.note = '',
  });

  @override
  final String id;
  final String medicationId;

  /// Day the dose belongs to.
  final DateTime day;

  /// Planned minute of the day; the actual one for as-needed doses.
  final int minutes;
  final DoseStatus status;

  /// When it was really taken or skipped.
  final DateTime at;
  final double quantity;

  /// Reason for skipping, or a remark.
  final String note;

  bool get isTaken => status == DoseStatus.taken;

  @override
  List<Object?> get props => [
    id,
    medicationId,
    day,
    minutes,
    status,
    at,
    quantity,
    note,
  ];
}

/// Stock added by the user.
class Refill extends Entity {
  const Refill({
    required this.id,
    required this.medicationId,
    required this.at,
    required this.quantity,
    this.cost,
  });

  @override
  final String id;
  final String medicationId;
  final DateTime at;
  final double quantity;
  final double? cost;

  @override
  List<Object?> get props => [id, medicationId, at, quantity, cost];
}
