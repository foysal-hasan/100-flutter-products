import 'package:staffly/core/core.dart';

const departments = ['Engineering', 'Design', 'Sales', 'Operations', 'People'];

/// Employee record of the signed-in user.
const currentEmployeeId = 'me';

class Employee extends Entity {
  const Employee({
    required this.id,
    required this.name,
    required this.role,
    required this.department,
    required this.email,
    required this.joined,
    required this.leaveAllowance,
    this.phone = '',
    this.city = '',
    this.managerId,
    this.birthday,
    this.weeklyHours = 40,
    this.emergencyContact = '',
  });

  @override
  final String id;
  final String name;
  final String role;
  final String department;
  final String email;
  final DateTime joined;

  /// Leave days per full year.
  final int leaveAllowance;
  final String phone;
  final String city;
  final String? managerId;
  final DateTime? birthday;
  final int weeklyHours;
  final String emergencyContact;

  bool matches(String query) =>
      '$name $role $city'.toLowerCase().contains(query.toLowerCase());

  /// Full years with the company on [date].
  int yearsOn(DateTime date) {
    final years = date.year - joined.year;
    final reached =
        date.month > joined.month ||
        date.month == joined.month && date.day >= joined.day;
    return reached ? years : years - 1;
  }

  Employee withManager(String? managerId) => Employee(
    id: id,
    name: name,
    role: role,
    department: department,
    email: email,
    joined: joined,
    leaveAllowance: leaveAllowance,
    phone: phone,
    city: city,
    managerId: managerId,
    birthday: birthday,
    weeklyHours: weeklyHours,
    emergencyContact: emergencyContact,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    role,
    department,
    email,
    joined,
    leaveAllowance,
    phone,
    city,
    managerId,
    birthday,
    weeklyHours,
    emergencyContact,
  ];
}

/// Everyone who reports to [managerId], directly or through others.
Set<String> reportsOf(String managerId, Iterable<Employee> employees) {
  final result = <String>{};
  final open = [managerId];
  while (open.isNotEmpty) {
    final current = open.removeLast();
    for (final e in employees) {
      if (e.managerId == current && e.id != managerId && result.add(e.id)) {
        open.add(e.id);
      }
    }
  }
  return result;
}

/// People who could manage [employeeId] without creating a loop.
List<Employee> possibleManagers(
  String? employeeId,
  Iterable<Employee> employees,
) {
  final below = employeeId == null
      ? const <String>{}
      : reportsOf(employeeId, employees);
  return employees
      .where((e) => e.id != employeeId && !below.contains(e.id))
      .toList();
}

enum CelebrationKind { birthday, anniversary }

class Celebration {
  const Celebration(this.employee, this.kind, this.date, this.years);

  final Employee employee;
  final CelebrationKind kind;
  final DateTime date;

  /// Years with the company; zero for birthdays, because age is private.
  final int years;
}

/// Birthdays and work anniversaries in the next [days] days, soonest first.
/// A 29 February date is celebrated on 1 March in common years.
List<Celebration> upcomingCelebrations(
  Iterable<Employee> employees,
  DateTime now, {
  int days = 30,
}) {
  final today = now.dateOnly;
  final last = DateTime(today.year, today.month, today.day + days);
  DateTime next(DateTime date) {
    final thisYear = DateTime(today.year, date.month, date.day);
    return thisYear.isBefore(today)
        ? DateTime(today.year + 1, date.month, date.day)
        : thisYear;
  }

  return [
      for (final e in employees) ...[
        if (e.birthday case final birthday?)
          Celebration(e, CelebrationKind.birthday, next(birthday), 0),
        if (next(e.joined).year > e.joined.year)
          Celebration(
            e,
            CelebrationKind.anniversary,
            next(e.joined),
            next(e.joined).year - e.joined.year,
          ),
      ],
    ].where((c) => !c.date.isAfter(last)).toList()
    ..sort((a, b) => a.date.compareTo(b.date));
}
