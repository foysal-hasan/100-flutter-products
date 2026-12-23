import 'package:staffly/core/core.dart';

import 'employee.dart';

enum Role {
  employee('Employee', 'Own leave, time and profile'),
  manager('Team manager', 'Also decides for everyone below them'),
  hr('HR admin', 'Manages everyone and every setting');

  const Role(this.label, this.description);

  final String label;
  final String description;
}

/// What the signed-in user may do, given the current reporting lines.
class Access extends Equatable {
  Access(
    this.role,
    Iterable<Employee> employees, {
    this.selfId = currentEmployeeId,
  }) : _team = role == Role.manager ? reportsOf(selfId, employees) : const {};

  final Role role;
  final String selfId;
  final Set<String> _team;

  bool get isHr => role == Role.hr;
  bool get canManage => role != Role.employee;

  bool manages(String employeeId) => isHr || _team.contains(employeeId);

  /// Nobody decides on their own request, not even HR.
  bool canDecide(String employeeId) =>
      employeeId != selfId && manages(employeeId);

  /// Private details: phone, emergency contact, balances, documents.
  bool canSeePrivate(String employeeId) =>
      employeeId == selfId || manages(employeeId);

  @override
  List<Object?> get props => [role, selfId, _team];
}
