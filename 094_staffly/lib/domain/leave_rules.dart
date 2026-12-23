import 'package:staffly/core/core.dart';

import 'employee.dart';
import 'leave_request.dart';

class LeaveBalance extends Equatable {
  const LeaveBalance(this.entitled, this.used, this.pending);

  final double entitled;

  /// Approved days of the year, taken or planned.
  final double used;
  final double pending;

  double get left => entitled - used;

  /// What can still be requested.
  double get available => left - pending;

  @override
  List<Object?> get props => [entitled, used, pending];
}

/// Annual leave earned in [year]. Joining during the year earns one twelfth
/// per remaining month, the joining month included, rounded to half days.
double entitlement(Employee employee, int year) {
  if (employee.joined.year > year) return 0;
  if (employee.joined.year < year) return employee.leaveAllowance.toDouble();
  final months = 13 - employee.joined.month;
  return (employee.leaveAllowance * months / 12 * 2).round() / 2;
}

LeaveBalance leaveBalance(
  Employee employee,
  Iterable<LeaveRequest> requests,
  Iterable<PublicHoliday> holidays,
  int year,
) {
  double sum(LeaveStatus status) => requests
      .where(
        (r) =>
            r.employeeId == employee.id &&
            r.type.usesAllowance &&
            r.status == status,
      )
      .fold(0, (total, r) => total + r.days(holidays, year: year));
  return LeaveBalance(
    entitlement(employee, year),
    sum(LeaveStatus.approved),
    sum(LeaveStatus.pending),
  );
}

/// Why [request] cannot be sent, or null when it is fine.
String? leaveProblem(
  LeaveRequest request, {
  required Employee employee,
  required Iterable<LeaveRequest> requests,
  required Iterable<PublicHoliday> holidays,
  required DateTime now,
}) {
  if (request.end.dateOnly.isBefore(request.start.dateOnly)) {
    return 'The last day is before the first day.';
  }
  if (request.type != LeaveType.sick &&
      request.start.dateOnly.isBefore(now.dateOnly)) {
    return 'Only sick leave can start in the past.';
  }
  if (request.days(holidays) == 0) {
    return 'These days are weekends or public holidays already.';
  }
  final clash = requests.any(
    (r) =>
        r.id != request.id &&
        r.employeeId == request.employeeId &&
        r.status.isLive &&
        r.overlaps(request),
  );
  if (clash) return 'You already have leave on some of these days.';
  if (request.type.usesAllowance) {
    for (var year = request.start.year; year <= request.end.year; year++) {
      final needed = request.days(holidays, year: year);
      final available = leaveBalance(
        employee,
        requests.where((r) => r.id != request.id),
        holidays,
        year,
      ).available;
      if (needed > available) {
        return 'Only ${formatDays(available < 0 ? 0 : available)} left for $year.';
      }
    }
  }
  return null;
}

/// Colleagues of the same department who are away during [request].
List<(Employee, LeaveRequest)> teamConflicts(
  LeaveRequest request,
  Iterable<Employee> employees,
  Iterable<LeaveRequest> requests,
) {
  final byId = {for (final e in employees) e.id: e};
  final department = byId[request.employeeId]?.department;
  return [
    for (final r in requests)
      if (r.id != request.id &&
          r.employeeId != request.employeeId &&
          r.status == LeaveStatus.approved &&
          r.overlaps(request))
        if (byId[r.employeeId] case final e? when e.department == department)
          (e, r),
  ];
}

/// Approved leave covering [day].
Map<String, LeaveRequest> awayOn(
  DateTime day,
  Iterable<LeaveRequest> requests,
) => {
  for (final r in requests)
    if (r.status == LeaveStatus.approved && r.covers(day)) r.employeeId: r,
};

/// `1 day`, `2.5 days`.
String formatDays(double days) {
  final text = days == days.roundToDouble()
      ? days.toStringAsFixed(0)
      : days.toStringAsFixed(1);
  return '$text ${days == 1 ? 'day' : 'days'}';
}
