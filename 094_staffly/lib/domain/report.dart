import 'employee.dart';
import 'leave_request.dart';
import 'leave_rules.dart';

/// Approved [type] days in each of the last [months] months, oldest first.
List<(DateTime, double)> daysPerMonth(
  Iterable<LeaveRequest> requests,
  Iterable<PublicHoliday> holidays,
  LeaveType type,
  DateTime now, {
  int months = 6,
}) => [
  for (var back = months - 1; back >= 0; back--)
    () {
      final month = DateTime(now.year, now.month - back);
      final last = DateTime(month.year, month.month + 1, 0);
      var days = 0.0;
      for (final r in requests) {
        if (r.type != type || r.status != LeaveStatus.approved) continue;
        final start = r.start.isBefore(month) ? month : r.start;
        final end = r.end.isAfter(last) ? last : r.end;
        if (end.isBefore(start)) continue;
        days += LeaveRequest(
          id: r.id,
          employeeId: r.employeeId,
          start: start,
          end: end,
          reason: '',
          halfDay: r.halfDay,
        ).days(holidays);
      }
      return (month, days);
    }(),
];

/// Leave balances as spreadsheet-safe CSV.
String leaveCsv(
  Iterable<Employee> employees,
  Iterable<LeaveRequest> requests,
  Iterable<PublicHoliday> holidays,
  int year,
) {
  String cell(String text) {
    final safe = RegExp(r'^[=+\-@]').hasMatch(text) ? "'$text" : text;
    return RegExp('[",\n]').hasMatch(safe)
        ? '"${safe.replaceAll('"', '""')}"'
        : safe;
  }

  return [
    'Name,Department,Year,Entitled,Approved,Pending,Left',
    for (final e in employees)
      () {
        final b = leaveBalance(e, requests, holidays, year);
        return [
          cell(e.name),
          cell(e.department),
          '$year',
          for (final v in [b.entitled, b.used, b.pending, b.left])
            v.toStringAsFixed(1),
        ].join(',');
      }(),
  ].join('\n');
}
