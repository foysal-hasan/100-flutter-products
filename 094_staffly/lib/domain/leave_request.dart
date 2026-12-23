import 'package:staffly/core/core.dart';

enum LeaveStatus {
  pending('Pending'),
  approved('Approved'),
  rejected('Rejected'),
  cancelled('Cancelled');

  const LeaveStatus(this.label);

  final String label;

  bool get isLive => this == pending || this == approved;
}

enum LeaveType {
  annual('Annual leave', Icons.beach_access_outlined),
  sick('Sick leave', Icons.healing_outlined),
  parental('Parental leave', Icons.child_care_outlined),
  unpaid('Unpaid leave', Icons.event_busy_outlined);

  const LeaveType(this.label, this.icon);

  final String label;
  final IconData icon;

  /// Only annual leave uses the yearly allowance.
  bool get usesAllowance => this == annual;
}

/// A company-wide day off.
class PublicHoliday extends Entity {
  const PublicHoliday({
    required this.id,
    required this.date,
    required this.name,
  });

  @override
  final String id;
  final DateTime date;
  final String name;

  @override
  List<Object?> get props => [id, date, name];
}

class LeaveRequest extends Entity {
  const LeaveRequest({
    required this.id,
    required this.employeeId,
    required this.start,
    required this.end,
    required this.reason,
    this.type = LeaveType.annual,
    this.halfDay = false,
    this.status = LeaveStatus.pending,
    this.decidedBy = '',
    this.comment = '',
  });

  @override
  final String id;
  final String employeeId;
  final DateTime start;
  final DateTime end;
  final String reason;
  final LeaveType type;

  /// Only for a single day.
  final bool halfDay;
  final LeaveStatus status;
  final String decidedBy;
  final String comment;

  bool covers(DateTime day) =>
      !day.dateOnly.isBefore(start.dateOnly) &&
      !day.dateOnly.isAfter(end.dateOnly);

  bool overlaps(LeaveRequest other) =>
      !start.dateOnly.isAfter(other.end.dateOnly) &&
      !other.start.dateOnly.isAfter(end.dateOnly);

  /// Working days taken, without weekends and public [holidays]. Counts only
  /// days inside [year] when given, so requests across New Year are split.
  double days(Iterable<PublicHoliday> holidays, {int? year}) {
    final free = {for (final h in holidays) h.date.dateOnly};
    var count = 0;
    for (
      var day = start.dateOnly;
      !day.isAfter(end.dateOnly);
      day = DateTime(day.year, day.month, day.day + 1)
    ) {
      if (day.weekday <= DateTime.friday &&
          !free.contains(day) &&
          (year == null || day.year == year)) {
        count++;
      }
    }
    return halfDay && count == 1 ? 0.5 : count.toDouble();
  }

  /// Leave that already started can no longer be cancelled.
  bool canCancel(DateTime now) =>
      status == LeaveStatus.pending ||
      status == LeaveStatus.approved && start.dateOnly.isAfter(now.dateOnly);

  LeaveRequest decide(
    LeaveStatus status, {
    required String by,
    String comment = '',
  }) => LeaveRequest(
    id: id,
    employeeId: employeeId,
    start: start,
    end: end,
    reason: reason,
    type: type,
    halfDay: halfDay,
    status: status,
    decidedBy: by,
    comment: comment,
  );

  @override
  List<Object?> get props => [
    id,
    employeeId,
    start,
    end,
    reason,
    type,
    halfDay,
    status,
    decidedBy,
    comment,
  ];
}
