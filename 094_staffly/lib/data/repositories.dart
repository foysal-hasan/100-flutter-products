import 'package:staffly/core/core.dart';

import '../domain/employee.dart';
import '../domain/leave_request.dart';
import '../domain/onboarding.dart';
import '../domain/records.dart';
import '../domain/time_entry.dart';

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

RestRepository<Employee> employeeRepository(ApiClient api) =>
    RestRepository<Employee>(
      api: api,
      path: '/employees',
      fromJson: (j) => Employee(
        id: j['id'] as String,
        name: j['name'] as String,
        role: j['role'] as String,
        department: j['department'] as String,
        email: j['email'] as String,
        joined: DateTime.parse(j['joined'] as String),
        leaveAllowance: j['leaveAllowance'] as int,
        phone: j['phone'] as String? ?? '',
        city: j['city'] as String? ?? '',
        managerId: j['managerId'] as String?,
        birthday: _date(j['birthday']),
        weeklyHours: j['weeklyHours'] as int? ?? 40,
        emergencyContact: j['emergencyContact'] as String? ?? '',
      ),
      toJson: (e) => {
        'id': e.id,
        'name': e.name,
        'role': e.role,
        'department': e.department,
        'email': e.email,
        'joined': e.joined.toIso8601String(),
        'leaveAllowance': e.leaveAllowance,
        'phone': e.phone,
        'city': e.city,
        'managerId': e.managerId,
        'birthday': e.birthday?.toIso8601String(),
        'weeklyHours': e.weeklyHours,
        'emergencyContact': e.emergencyContact,
      },
    );

RestRepository<LeaveRequest> leaveRepository(ApiClient api) =>
    RestRepository<LeaveRequest>(
      api: api,
      path: '/leave',
      fromJson: (j) => LeaveRequest(
        id: j['id'] as String,
        employeeId: j['employeeId'] as String,
        start: DateTime.parse(j['start'] as String),
        end: DateTime.parse(j['end'] as String),
        reason: j['reason'] as String,
        type: LeaveType.values.byName(j['type'] as String),
        halfDay: j['halfDay'] as bool? ?? false,
        status: LeaveStatus.values.byName(j['status'] as String),
        decidedBy: j['decidedBy'] as String? ?? '',
        comment: j['comment'] as String? ?? '',
      ),
      toJson: (r) => {
        'id': r.id,
        'employeeId': r.employeeId,
        'start': r.start.toIso8601String(),
        'end': r.end.toIso8601String(),
        'reason': r.reason,
        'type': r.type.name,
        'halfDay': r.halfDay,
        'status': r.status.name,
        'decidedBy': r.decidedBy,
        'comment': r.comment,
      },
    );

RestRepository<PublicHoliday> holidayRepository(ApiClient api) =>
    RestRepository<PublicHoliday>(
      api: api,
      path: '/holidays',
      fromJson: (j) => PublicHoliday(
        id: j['id'] as String,
        date: DateTime.parse(j['date'] as String),
        name: j['name'] as String,
      ),
      toJson: (h) => {
        'id': h.id,
        'date': h.date.toIso8601String(),
        'name': h.name,
      },
    );

RestRepository<TimeEntry> timeRepository(ApiClient api) =>
    RestRepository<TimeEntry>(
      api: api,
      path: '/time_entries',
      fromJson: (j) => TimeEntry(
        id: j['id'] as String,
        employeeId: j['employeeId'] as String,
        start: DateTime.parse(j['start'] as String),
        end: _date(j['end']),
        breakMinutes: j['breakMinutes'] as int? ?? 0,
        remote: j['remote'] as bool? ?? false,
        note: j['note'] as String? ?? '',
      ),
      toJson: (e) => {
        'id': e.id,
        'employeeId': e.employeeId,
        'start': e.start.toIso8601String(),
        'end': e.end?.toIso8601String(),
        'breakMinutes': e.breakMinutes,
        'remote': e.remote,
        'note': e.note,
      },
    );

RestRepository<Onboarding> onboardingRepository(ApiClient api) =>
    RestRepository<Onboarding>(
      api: api,
      path: '/onboarding',
      fromJson: (j) => Onboarding(
        id: j['id'] as String,
        employeeId: j['employeeId'] as String,
        startDate: DateTime.parse(j['startDate'] as String),
        tasks: [
          for (final t in (j['tasks'] as List<dynamic>).cast<Json>())
            OnboardingTask(
              title: t['title'] as String,
              owner: TaskOwner.values.byName(t['owner'] as String),
              day: t['day'] as int,
              doneAt: _date(t['doneAt']),
              doneBy: t['doneBy'] as String? ?? '',
            ),
        ],
      ),
      toJson: (o) => {
        'id': o.id,
        'employeeId': o.employeeId,
        'startDate': o.startDate.toIso8601String(),
        'tasks': [
          for (final t in o.tasks)
            {
              'title': t.title,
              'owner': t.owner.name,
              'day': t.day,
              'doneAt': t.doneAt?.toIso8601String(),
              'doneBy': t.doneBy,
            },
        ],
      },
    );

RestRepository<EmployeeDocument> documentRepository(ApiClient api) =>
    RestRepository<EmployeeDocument>(
      api: api,
      path: '/documents',
      fromJson: (j) => EmployeeDocument(
        id: j['id'] as String,
        employeeId: j['employeeId'] as String,
        name: j['name'] as String,
        added: DateTime.parse(j['added'] as String),
        expires: _date(j['expires']),
      ),
      toJson: (d) => {
        'id': d.id,
        'employeeId': d.employeeId,
        'name': d.name,
        'added': d.added.toIso8601String(),
        'expires': d.expires?.toIso8601String(),
      },
    );

RestRepository<Announcement> newsRepository(ApiClient api) =>
    RestRepository<Announcement>(
      api: api,
      path: '/announcements',
      fromJson: (j) => Announcement(
        id: j['id'] as String,
        title: j['title'] as String,
        body: j['body'] as String,
        author: j['author'] as String,
        at: DateTime.parse(j['at'] as String),
        isPinned: j['isPinned'] as bool? ?? false,
        readBy: (j['readBy'] as List<dynamic>).cast<String>().toSet(),
      ),
      toJson: (a) => {
        'id': a.id,
        'title': a.title,
        'body': a.body,
        'author': a.author,
        'at': a.at.toIso8601String(),
        'isPinned': a.isPinned,
        'readBy': a.readBy.toList(),
      },
    );
