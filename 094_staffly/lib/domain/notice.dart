import 'package:staffly/core/core.dart';

import 'access.dart';
import 'employee.dart';
import 'leave_request.dart';
import 'leave_rules.dart';
import 'onboarding.dart';
import 'records.dart';
import 'time_entry.dart';

enum NoticeKind { approval, decision, forgotten, onboarding, document, news }

/// Alert derived from live data.
class Notice extends Equatable {
  const Notice(this.id, this.kind, this.title, this.detail, this.targetId);

  final String id;
  final NoticeKind kind;
  final String title;
  final String detail;
  final String targetId;

  @override
  List<Object?> get props => [id];
}

List<Notice> notices({
  required Iterable<Employee> employees,
  required Iterable<LeaveRequest> requests,
  required Iterable<TimeEntry> entries,
  required Iterable<Onboarding> onboardings,
  required Iterable<EmployeeDocument> documents,
  required Iterable<Announcement> news,
  required Access access,
  required DateTime now,
}) {
  final names = {for (final e in employees) e.id: e.name};
  String range(LeaveRequest r) => r.start.isSameDay(r.end)
      ? Fmt.dayMonth(r.start)
      : '${Fmt.dayMonth(r.start)} to ${Fmt.dayMonth(r.end)}';
  return [
    for (final e in entries)
      if (e.employeeId == access.selfId && e.isForgotten(now))
        Notice(
          'clock-${e.id}',
          NoticeKind.forgotten,
          'You forgot to clock out',
          'Started ${Fmt.weekday(e.start)}, ${Fmt.time(e.start)}',
          e.id,
        ),
    for (final r in requests)
      if (r.status == LeaveStatus.pending && access.canDecide(r.employeeId))
        Notice(
          'approve-${r.id}',
          NoticeKind.approval,
          '${names[r.employeeId] ?? 'Someone'} asks for leave',
          '${r.type.label}, ${range(r)}',
          r.id,
        ),
    for (final r in requests)
      if (r.employeeId == access.selfId &&
          r.decidedBy.isNotEmpty &&
          !r.end.dateOnly.isBefore(now.dateOnly) &&
          (r.status == LeaveStatus.approved ||
              r.status == LeaveStatus.rejected))
        Notice(
          'decision-${r.id}-${r.status.name}',
          NoticeKind.decision,
          'Leave ${r.status.label.toLowerCase()}',
          '${range(r)}, decided by ${r.decidedBy}',
          r.id,
        ),
    for (final o in onboardings)
      if (access.manages(o.employeeId) && o.overdueCount(now) > 0)
        Notice(
          'onboarding-${o.id}-${o.overdueCount(now)}',
          NoticeKind.onboarding,
          'Onboarding of ${names[o.employeeId] ?? 'a new hire'} is behind',
          '${o.overdueCount(now)} overdue, ${o.doneCount} of ${o.tasks.length} done',
          o.id,
        ),
    if (access.canManage)
      for (final d in documents)
        if (access.manages(d.employeeId) && d.needsRenewal(now))
          Notice(
            'document-${d.id}-${d.expires!.toIso8601String()}',
            NoticeKind.document,
            '${d.name} ${d.daysLeft(now)! < 0 ? 'expired' : 'expires soon'}',
            '${names[d.employeeId] ?? ''}, ${Fmt.date(d.expires!)}',
            d.employeeId,
          ),
    for (final n in news)
      if (!n.readBy.contains(access.selfId))
        Notice(
          'news-${n.id}',
          NoticeKind.news,
          n.title,
          'From ${n.author}, ${Fmt.dayMonth(n.at)}',
          n.id,
        ),
  ];
}

/// Share of [employees] on approved leave per department on [day].
Map<String, double> absenceByDepartment(
  Iterable<Employee> employees,
  Iterable<LeaveRequest> requests,
  DateTime day,
) {
  final away = awayOn(day, requests);
  return {
    for (final d in departments)
      if (employees.where((e) => e.department == d).toList() case final team
          when team.isNotEmpty)
        d: team.where((e) => away.containsKey(e.id)).length / team.length,
  };
}
