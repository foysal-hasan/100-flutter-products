import 'package:flutter_test/flutter_test.dart';
import 'package:staffly/domain/access.dart';
import 'package:staffly/domain/employee.dart';
import 'package:staffly/domain/leave_request.dart';
import 'package:staffly/domain/leave_rules.dart';
import 'package:staffly/domain/onboarding.dart';
import 'package:staffly/domain/records.dart';
import 'package:staffly/domain/report.dart';
import 'package:staffly/domain/time_entry.dart';

/// A Monday.
final _now = DateTime(2026, 6, 1, 12);

Employee person(
  String id, {
  String? manager,
  DateTime? joined,
  DateTime? birthday,
  int hours = 40,
}) => Employee(
  id: id,
  name: id,
  role: 'R',
  department: 'Sales',
  email: 'a@example.com',
  joined: joined ?? DateTime(2020, 3, 10),
  leaveAllowance: 24,
  managerId: manager,
  birthday: birthday,
  weeklyHours: hours,
);

LeaveRequest leave(
  DateTime start,
  DateTime end, {
  String id = 'l',
  String employee = 'me',
  LeaveStatus status = LeaveStatus.approved,
  LeaveType type = LeaveType.annual,
  bool half = false,
}) => LeaveRequest(
  id: id,
  employeeId: employee,
  start: start,
  end: end,
  reason: '',
  status: status,
  type: type,
  halfDay: half,
);

TimeEntry entry(
  DateTime start,
  DateTime? end, {
  String id = 't',
  int pause = 0,
}) => TimeEntry(
  id: id,
  employeeId: 'me',
  start: start,
  end: end,
  breakMinutes: pause,
);

void main() {
  final holiday = PublicHoliday(
    id: 'h',
    date: DateTime(2027),
    name: 'New Year',
  );

  test('leave skips weekends and holidays and splits across years', () {
    final request = leave(DateTime(2026, 12, 30), DateTime(2027, 1, 5));
    expect(request.days([holiday]), 4);
    expect(request.days([holiday], year: 2026), 2);
    expect(request.days([holiday], year: 2027), 2);
    expect(
      leave(DateTime(2026, 6, 1), DateTime(2026, 6, 1), half: true).days([]),
      0.5,
    );
  });

  test('joining during the year earns a share, rounded to half days', () {
    expect(entitlement(person('a', joined: DateTime(2026, 7, 20)), 2026), 12);
    expect(entitlement(person('a', joined: DateTime(2026, 12)), 2026), 2);
    expect(entitlement(person('a'), 2026), 24);
    expect(entitlement(person('a', joined: DateTime(2027)), 2026), 0);
  });

  test('only approved annual leave is used, pending is reserved', () {
    final balance = leaveBalance(
      person('me'),
      [
        leave(DateTime(2026, 3, 2), DateTime(2026, 3, 6)),
        leave(
          DateTime(2026, 7, 6),
          DateTime(2026, 7, 7),
          status: LeaveStatus.pending,
        ),
        leave(DateTime(2026, 2, 2), DateTime(2026, 2, 6), type: LeaveType.sick),
        leave(
          DateTime(2026, 4, 6),
          DateTime(2026, 4, 7),
          status: LeaveStatus.rejected,
        ),
      ],
      const [],
      2026,
    );
    expect(balance.left, 19);
    expect(balance.available, 17);
  });

  test('impossible requests are explained', () {
    String? check(LeaveRequest r, [List<LeaveRequest> others = const []]) =>
        leaveProblem(
          r,
          employee: person('me'),
          requests: others,
          holidays: const [],
          now: _now,
        );
    final week = leave(DateTime(2026, 6, 8), DateTime(2026, 6, 12), id: 'x');
    expect(check(week), isNull);
    expect(check(leave(DateTime(2026, 6, 9), DateTime(2026, 6, 8))), isNotNull);
    expect(
      check(leave(DateTime(2026, 6, 6), DateTime(2026, 6, 7))),
      contains('weekends'),
    );
    expect(
      check(leave(DateTime(2026, 5, 29), DateTime(2026, 5, 29))),
      contains('sick'),
    );
    expect(
      check(
        leave(
          DateTime(2026, 5, 29),
          DateTime(2026, 5, 29),
          type: LeaveType.sick,
        ),
      ),
      isNull,
    );
    expect(
      check(week, [leave(DateTime(2026, 6, 12), DateTime(2026, 6, 15))]),
      contains('already'),
    );
    expect(
      check(leave(DateTime(2026, 6, 8), DateTime(2026, 7, 31))),
      contains('24 days'),
    );
  });

  test('managers decide for their whole line but never for themselves', () {
    final team = [
      person('boss'),
      person('me', manager: 'boss'),
      person('a', manager: 'me'),
      person('b', manager: 'a'),
      person('other', manager: 'boss'),
    ];
    final manager = Access(Role.manager, team);
    expect(manager.canDecide('b'), isTrue);
    expect(manager.canDecide('other'), isFalse);
    expect(manager.canDecide('me'), isFalse);
    expect(Access(Role.hr, team).canDecide('me'), isFalse);
    expect(Access(Role.hr, team).canDecide('boss'), isTrue);
    expect(Access(Role.employee, team).canDecide('a'), isFalse);
    expect(possibleManagers('me', team).map((e) => e.id), ['boss', 'other']);
  });

  test('long shifts lose at least half an hour of break', () {
    final start = DateTime(2026, 6, 1, 8);
    Duration worked(int hours, int pause) => entry(
      start,
      start.add(Duration(hours: hours)),
      pause: pause,
    ).worked(_now);
    expect(worked(8, 0), const Duration(hours: 7, minutes: 30));
    expect(worked(8, 60), const Duration(hours: 7));
    expect(worked(6, 0), const Duration(hours: 6));
  });

  test('time entries reject overlaps, the future and long breaks', () {
    final base = entry(
      DateTime(2026, 6, 1, 8),
      DateTime(2026, 6, 1, 10),
      id: 'a',
    );
    String? check(DateTime start, DateTime end, {int pause = 0}) =>
        timeProblem(entry(start, end, pause: pause), [base], _now);
    expect(check(DateTime(2026, 6, 1, 10), DateTime(2026, 6, 1, 11)), isNull);
    expect(
      check(DateTime(2026, 6, 1, 9), DateTime(2026, 6, 1, 11)),
      contains('overlaps'),
    );
    expect(
      check(DateTime(2026, 6, 1, 11), DateTime(2026, 6, 1, 13)),
      contains('future'),
    );
    expect(
      check(DateTime(2026, 6, 1, 10), DateTime(2026, 6, 1, 11), pause: 60),
      contains('break'),
    );
  });

  test('the weekly target drops for holidays and leave', () {
    final summary = weekSummary(
      person('me'),
      DateTime(2026, 6, 1),
      entries: [entry(DateTime(2026, 6, 1, 8), DateTime(2026, 6, 1, 12))],
      requests: [
        leave(DateTime(2026, 6, 3), DateTime(2026, 6, 3)),
        leave(DateTime(2026, 6, 4), DateTime(2026, 6, 4), half: true),
      ],
      holidays: [PublicHoliday(id: 'h', date: DateTime(2026, 6, 2), name: 'x')],
      now: _now,
    );
    expect(summary.target, const Duration(hours: 20));
    expect(summary.total, const Duration(hours: 4));
    expect(formatHours(summary.difference, signed: true), '−16h');
  });

  test('timesheets lock two weeks after the week ended', () {
    expect(isLocked(DateTime(2026, 5, 18), _now), isFalse);
    expect(isLocked(DateTime(2026, 5, 17), _now), isTrue);
  });

  test('celebrations cross the year and hide the first day', () {
    final result = upcomingCelebrations([
      person(
        'a',
        joined: DateTime(2024, 1, 5),
        birthday: DateTime(1990, 12, 31),
      ),
      person('new', joined: DateTime(2026, 12, 31)),
    ], DateTime(2026, 12, 20));
    expect(result.map((c) => (c.employee.id, c.years)), [('a', 0), ('a', 3)]);
  });

  test('onboarding tasks are due relative to the start', () {
    final onboarding = Onboarding(
      id: 'o',
      employeeId: 'a',
      startDate: DateTime(2026, 5, 31),
      tasks: onboardingTemplate,
    );
    expect(onboarding.overdueCount(_now), 3);
    final next = onboarding.toggle(0, by: 'A', now: _now);
    expect(next.doneCount, 1);
    expect(next.overdueCount(_now), 2);
    expect(next.toggle(0, by: 'A', now: _now).doneCount, 0);
  });

  test('documents warn thirty days ahead', () {
    EmployeeDocument document(DateTime? expires) => EmployeeDocument(
      id: 'd',
      employeeId: 'a',
      name: 'n',
      added: _now,
      expires: expires,
    );
    expect(document(null).needsRenewal(_now), isFalse);
    expect(document(DateTime(2026, 7, 1)).needsRenewal(_now), isTrue);
    expect(document(DateTime(2026, 7, 2)).needsRenewal(_now), isFalse);
  });

  test('monthly leave is cut at month borders', () {
    final months = daysPerMonth(
      [leave(DateTime(2026, 4, 30), DateTime(2026, 5, 4))],
      const [],
      LeaveType.annual,
      _now,
      months: 3,
    );
    expect(months.map((m) => m.$2), [1, 2, 0]);
  });
}
