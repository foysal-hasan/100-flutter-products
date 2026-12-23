import 'package:staffly/core/core.dart';

import '../../domain/access.dart';
import '../../domain/audit.dart';
import '../../domain/employee.dart';
import '../../domain/leave_request.dart';
import '../../domain/onboarding.dart';
import '../../domain/records.dart';
import '../../domain/time_entry.dart';
import 'preferences_cubit.dart';

/// Reads used across pages.
extension PeopleContext on BuildContext {
  /// All employees; the signed-in user appears under the account name.
  List<Employee> get employees {
    final name = watch<AccountCubit>().state.user?.name;
    return [
      for (final e in watch<CollectionCubit<Employee>>().items)
        e.id == currentEmployeeId && name != null ? _renamed(e, name) : e,
    ];
  }

  Employee? employee(String id) =>
      employees.where((e) => e.id == id).firstOrNull;

  Access get access => Access(
    watch<PreferencesCubit>().state.role,
    watch<CollectionCubit<Employee>>().items,
  );

  List<LeaveRequest> get leave => watch<CollectionCubit<LeaveRequest>>().items;

  List<PublicHoliday> get holidays =>
      watch<CollectionCubit<PublicHoliday>>().items;

  List<TimeEntry> get timeEntries => watch<CollectionCubit<TimeEntry>>().items;

  static Employee _renamed(Employee e, String name) => e.name == name
      ? e
      : Employee(
          id: e.id,
          name: name,
          role: e.role,
          department: e.department,
          email: e.email,
          joined: e.joined,
          leaveAllowance: e.leaveAllowance,
          phone: e.phone,
          city: e.city,
          managerId: e.managerId,
          birthday: e.birthday,
          weeklyHours: e.weeklyHours,
          emergencyContact: e.emergencyContact,
        );
}

/// Use cases that write the audit trail.
class PeopleDesk {
  PeopleDesk.of(BuildContext context)
    : _employees = context.read<CollectionCubit<Employee>>(),
      _leave = context.read<CollectionCubit<LeaveRequest>>(),
      _time = context.read<CollectionCubit<TimeEntry>>(),
      _onboarding = context.read<CollectionCubit<Onboarding>>(),
      _documents = context.read<CollectionCubit<EmployeeDocument>>(),
      _audit = context.read<CollectionCubit<AuditEntry>>(),
      actor = context.read<AccountCubit>().state.user?.name ?? 'You';

  final CollectionCubit<Employee> _employees;
  final CollectionCubit<LeaveRequest> _leave;
  final CollectionCubit<TimeEntry> _time;
  final CollectionCubit<Onboarding> _onboarding;
  final CollectionCubit<EmployeeDocument> _documents;
  final CollectionCubit<AuditEntry> _audit;
  final String actor;

  String _name(String id) => id == currentEmployeeId
      ? actor
      : _employees.byId(id)?.name ?? 'a former employee';

  void log(String area, String summary) => _audit.add(
    AuditEntry(
      id: newId(),
      area: area,
      actor: actor,
      summary: summary,
      at: DateTime.now(),
    ),
  );

  /// Saves the record. New hires also get the onboarding checklist.
  Future<void> saveEmployee(Employee employee) async {
    final isNew = _employees.byId(employee.id) == null;
    final saved = await (isNew
        ? _employees.add(employee)
        : _employees.update(employee));
    if (!saved) return;
    log('People', '${isNew ? 'Added' : 'Edited'} ${employee.name}');
    if (isNew) {
      await _onboarding.add(
        Onboarding(
          id: newId(),
          employeeId: employee.id,
          startDate: employee.joined,
          tasks: onboardingTemplate,
        ),
      );
    }
  }

  /// Removes someone; their reports move up to the next manager.
  Future<void> removeEmployee(Employee employee) async {
    final reports = _employees.items
        .where((e) => e.managerId == employee.id)
        .toList();
    if (!await _employees.remove(employee.id)) return;
    for (final e in reports) {
      await _employees.update(e.withManager(employee.managerId));
    }
    log('People', 'Removed ${employee.name}');
  }

  Future<void> requestLeave(LeaveRequest request) async {
    if (await _leave.add(request)) {
      log('Leave', 'Requested ${request.type.label.toLowerCase()}');
    }
  }

  Future<void> decideLeave(
    LeaveRequest request,
    LeaveStatus status, {
    String comment = '',
  }) async {
    final next = request.decide(
      status,
      by: status == LeaveStatus.cancelled ? request.decidedBy : actor,
      comment: comment.trim(),
    );
    if (!await _leave.update(next)) return;
    log(
      'Leave',
      '${status.label} ${request.type.label.toLowerCase()} of ${_name(request.employeeId)}',
    );
  }

  Future<void> undoDecision(LeaveRequest before) async {
    if (await _leave.update(before)) {
      log('Leave', 'Undid the last decision for ${_name(before.employeeId)}');
    }
  }

  Future<void> clockIn({required bool remote}) => _time.add(
    TimeEntry(
      id: newId(),
      employeeId: currentEmployeeId,
      start: DateTime.now(),
      remote: remote,
    ),
  );

  Future<void> clockOut(TimeEntry entry, int breakMinutes) =>
      _time.update(entry.stop(DateTime.now(), breakMinutes));

  Future<void> saveTime(TimeEntry entry) async {
    final isNew = _time.byId(entry.id) == null;
    final saved = await (isNew ? _time.add(entry) : _time.update(entry));
    if (saved) {
      log(
        'Time',
        '${isNew ? 'Added' : 'Corrected'} a time entry of ${_name(entry.employeeId)}',
      );
    }
  }

  Future<void> toggleTask(Onboarding onboarding, int index) async {
    final task = onboarding.tasks[index];
    final next = onboarding.toggle(index, by: actor, now: DateTime.now());
    if (await _onboarding.update(next)) {
      log(
        'Onboarding',
        '${task.isDone ? 'Reopened' : 'Completed'} "${task.title}" for ${_name(onboarding.employeeId)}',
      );
    }
  }

  Future<void> addDocument(EmployeeDocument document) async {
    if (await _documents.add(document)) {
      log(
        'Documents',
        'Added ${document.name} for ${_name(document.employeeId)}',
      );
    }
  }

  Future<void> removeDocument(EmployeeDocument document) async {
    if (await _documents.remove(document.id)) {
      log(
        'Documents',
        'Removed ${document.name} of ${_name(document.employeeId)}',
      );
    }
  }
}
