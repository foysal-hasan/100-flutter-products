import 'dart:math' as math;

import 'package:fuelmate/core/core.dart';

/// Recurring maintenance, due after a distance, a time, or whichever is first.
class ServiceTask extends Entity {
  const ServiceTask({
    required this.id,
    required this.vehicleId,
    required this.title,
    required this.lastOdometer,
    required this.lastDate,
    this.intervalKm,
    this.intervalMonths,
  }) : assert(intervalKm != null || intervalMonths != null);

  @override
  final String id;
  final String vehicleId;
  final String title;
  final int? intervalKm;
  final int? intervalMonths;
  final int lastOdometer;
  final DateTime lastDate;

  int? get dueOdometer =>
      intervalKm == null ? null : lastOdometer + intervalKm!;

  DateTime? get dueDate => intervalMonths == null
      ? null
      : DateTime(lastDate.year, lastDate.month + intervalMonths!, lastDate.day);

  ServiceTask doneAt(int odometer, DateTime date) => ServiceTask(
    id: id,
    vehicleId: vehicleId,
    title: title,
    intervalKm: intervalKm,
    intervalMonths: intervalMonths,
    lastOdometer: odometer,
    lastDate: date,
  );

  @override
  List<Object?> get props => [
    id,
    vehicleId,
    title,
    intervalKm,
    intervalMonths,
    lastOdometer,
    lastDate,
  ];
}

enum ServiceUrgency { overdue, soon, fine }

/// Where a task stands for a given odometer and day.
class ServiceStatus {
  ServiceStatus(this.task, {required int odometer, required DateTime now})
    : remainingKm = task.dueOdometer == null
          ? null
          : task.dueOdometer! - odometer,
      remainingDays = task.dueDate?.dateOnly.difference(now.dateOnly).inDays,
      wear = math.max(
        task.intervalKm == null
            ? 0
            : (odometer - task.lastOdometer) / task.intervalKm!,
        task.dueDate == null
            ? 0
            : now.difference(task.lastDate).inHours /
                  task.dueDate!.difference(task.lastDate).inHours,
      );

  final ServiceTask task;
  final int? remainingKm;
  final int? remainingDays;

  /// Share of the interval used up; above one when overdue.
  final double wear;

  ServiceUrgency get urgency {
    if ((remainingKm ?? 1) <= 0 || (remainingDays ?? 1) <= 0) {
      return ServiceUrgency.overdue;
    }
    return (remainingKm ?? 10000) <= 1000 || (remainingDays ?? 365) <= 30
        ? ServiceUrgency.soon
        : ServiceUrgency.fine;
  }

  /// Day the task is expected to fall due at the current driving pace.
  DateTime? expectedOn(DateTime now, double kmPerDay) {
    final byDistance = remainingKm == null || kmPerDay <= 0
        ? null
        : now.add(Duration(days: (remainingKm! / kmPerDay).ceil()));
    final byTime = task.dueDate;
    if (byDistance == null) return byTime;
    if (byTime == null) return byDistance;
    return byDistance.isBefore(byTime) ? byDistance : byTime;
  }
}

/// A completed visit.
class ServiceRecord extends Entity {
  const ServiceRecord({
    required this.id,
    required this.vehicleId,
    required this.title,
    required this.date,
    required this.odometer,
    required this.cents,
    required this.workshop,
    this.taskId,
    this.notes = '',
  });

  @override
  final String id;
  final String vehicleId;

  /// Reminder this visit completed. Null for one-off repairs.
  final String? taskId;
  final String title;
  final DateTime date;
  final int odometer;
  final int cents;
  final String workshop;
  final String notes;

  @override
  List<Object?> get props => [
    id,
    vehicleId,
    taskId,
    title,
    date,
    odometer,
    cents,
    workshop,
    notes,
  ];
}
