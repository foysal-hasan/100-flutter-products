import 'package:clinicly/core/core.dart';

import 'appointment.dart';
import 'doctor.dart';
import 'patient.dart';

double roundCents(double value) => (value * 100).roundToDouble() / 100;

/// Price split between insurance and patient.
class Cost extends Equatable {
  const Cost({required this.total, required this.covered});

  final double total;
  final double covered;

  double get due => roundCents(total - covered);

  @override
  List<Object?> get props => [total, covered];
}

/// Insurance pays only when the doctor accepts the plan.
Cost estimateCost(Doctor doctor, VisitType type, InsurancePlan plan) {
  final total = roundCents(doctor.fee * type.feeFactor);
  return Cost(
    total: total,
    covered: doctor.accepts(plan) ? roundCents(total * plan.coverage) : 0,
  );
}

/// Cancelling is free until a day before; afterwards half the price is due and
/// insurance does not cover it.
const freeCancellation = Duration(hours: 24);

double cancellationFee(Appointment visit, Doctor doctor, DateTime now) =>
    visit.start.difference(now) >= freeCancellation
    ? 0
    : roundCents(doctor.fee * visit.type.feeFactor / 2);

enum BillStatus { due, overdue, paid }

class Bill extends Entity {
  const Bill({
    required this.id,
    required this.appointmentId,
    required this.title,
    required this.total,
    required this.covered,
    required this.issuedAt,
    this.paidAt,
    this.method,
  });

  @override
  final String id;
  final String appointmentId;
  final String title;
  final double total;
  final double covered;
  final DateTime issuedAt;
  final DateTime? paidAt;
  final String? method;

  double get due => roundCents(total - covered);

  DateTime get dueBy =>
      DateTime(issuedAt.year, issuedAt.month, issuedAt.day + 30);

  BillStatus statusAt(DateTime now) => paidAt != null
      ? BillStatus.paid
      : now.dateOnly.isAfter(dueBy)
      ? BillStatus.overdue
      : BillStatus.due;

  Bill paid(DateTime at, String method) => Bill(
    id: id,
    appointmentId: appointmentId,
    title: title,
    total: total,
    covered: covered,
    issuedAt: issuedAt,
    paidAt: at,
    method: method,
  );

  @override
  List<Object?> get props => [
    id,
    appointmentId,
    title,
    total,
    covered,
    issuedAt,
    paidAt,
    method,
  ];
}

double outstanding(Iterable<Bill> bills) => roundCents(
  bills.where((b) => b.paidAt == null).fold(0, (sum, b) => sum + b.due),
);
