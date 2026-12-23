import 'package:staffly/core/core.dart';

import 'mock_seed.dart';

Json _employee(
  String id,
  String name,
  String role,
  String department,
  int joined,
  String city, {
  String? manager,
  int birthdayIn = 60,
  int hours = 40,
}) => {
  'id': id,
  'name': name,
  'role': role,
  'department': department,
  'email': '${name.toLowerCase().replaceAll(' ', '.')}@example.com',
  'joined': seedDay(-joined),
  'leaveAllowance': 25,
  'phone': '+1 555 03${joined % 90 + 10}',
  'city': city,
  'managerId': manager,
  'birthday': seedDay(birthdayIn - 365 * 34 - 8),
  'weeklyHours': hours,
  'emergencyContact': 'Partner, +1 555 0199',
};

final List<Json> seedEmployees = [
  _employee(
    'e1',
    'Imogen Hart',
    'Managing Director',
    'Operations',
    3620,
    'Bristol',
    birthdayIn: 140,
  ),
  _employee(
    'me',
    'Alex Morgan',
    'Engineering Manager',
    'Engineering',
    1450,
    'Bristol',
    manager: 'e1',
    birthdayIn: 90,
  ),
  _employee(
    'e2',
    'Rafael Couto',
    'Mobile Engineer',
    'Engineering',
    540,
    'Porto',
    manager: 'me',
    birthdayIn: 6,
  ),
  _employee(
    'e3',
    'Sunniva Dahl',
    'Backend Engineer',
    'Engineering',
    356,
    'Oslo',
    manager: 'me',
    birthdayIn: 200,
  ),
  _employee(
    'e12',
    'Noor Haddad',
    'Quality Engineer',
    'Engineering',
    820,
    'Bristol',
    manager: 'me',
    birthdayIn: 18,
    hours: 32,
  ),
  _employee(
    'e13',
    'Owen Blyth',
    'Junior Engineer',
    'Engineering',
    9,
    'Bristol',
    manager: 'e2',
    birthdayIn: 250,
  ),
  _employee(
    'e4',
    'Keiko Arata',
    'Lead Designer',
    'Design',
    980,
    'Bristol',
    manager: 'e1',
    birthdayIn: 75,
  ),
  _employee(
    'e5',
    'Jonah Pryce',
    'Product Designer',
    'Design',
    95,
    'Leeds',
    manager: 'e4',
    birthdayIn: 33,
  ),
  _employee(
    'e6',
    'Zahra Karim',
    'Head of Sales',
    'Sales',
    1340,
    'Bristol',
    manager: 'e1',
    birthdayIn: 120,
  ),
  _employee(
    'e7',
    'Milo Ferrant',
    'Account Executive',
    'Sales',
    400,
    'Lyon',
    manager: 'e6',
    birthdayIn: 11,
  ),
  _employee(
    'e14',
    'Ruth Adeyemi',
    'Account Executive',
    'Sales',
    1083,
    'Bristol',
    manager: 'e6',
    birthdayIn: 170,
  ),
  _employee(
    'e8',
    'Greta Olsen',
    'Operations Lead',
    'Operations',
    2100,
    'Bristol',
    manager: 'e1',
    birthdayIn: 300,
  ),
  _employee(
    'e9',
    'Tomas Riedl',
    'Office Coordinator',
    'Operations',
    320,
    'Bristol',
    manager: 'e8',
    birthdayIn: 45,
    hours: 24,
  ),
  _employee(
    'e10',
    'Adaeze Nwosu',
    'Head of People',
    'People',
    760,
    'Bristol',
    manager: 'e1',
    birthdayIn: 220,
  ),
  _employee(
    'e11',
    'Callum Reyes',
    'Recruiter',
    'People',
    45,
    'Bristol',
    manager: 'e10',
    birthdayIn: 3,
  ),
];

/// Office days of the past three weeks plus running clocks for today.
List<Json> seedTime() {
  final now = DateTime.now();
  final away = {'e4', 'e14', 'e9'};
  final result = <Json>[];
  for (final (index, employee) in seedEmployees.indexed) {
    final id = employee['id'] as String;
    for (var back = 1; back <= 20; back++) {
      final day = DateTime(now.year, now.month, now.day - back);
      if (day.weekday > DateTime.friday || away.contains(id)) continue;
      if (id == 'e13' && back > 9) continue;
      // One forgotten day makes the timesheet look real.
      if (id == 'me' && (back == 7 || back == 9)) continue;
      final shift = (back * 7 + index * 5) % 9 * 5;
      final start = day.add(Duration(hours: 8, minutes: 20 + shift));
      final hours = id == 'e12' ? 6 : 8;
      result.add({
        'id': 't$id-$back',
        'employeeId': id,
        'start': start.toIso8601String(),
        'end': start
            .add(Duration(hours: hours, minutes: 25 + (back * index) % 50))
            .toIso8601String(),
        'breakMinutes': back.isEven ? 30 : 45,
        'remote': (back + index) % 3 == 0,
        'note': id == 'me' && back == 1 ? 'Release planning' : '',
      });
    }
    // Before a normal morning, everyone started within the last two hours.
    if (away.contains(id) || index % 6 == 5) continue;
    final morning = DateTime(now.year, now.month, now.day, 8, 15 + index * 3);
    final recent = now.subtract(Duration(minutes: 20 + index * 7));
    final midnight = DateTime(now.year, now.month, now.day);
    final start = now.difference(morning).inMinutes > 20
        ? morning
        : recent.isBefore(midnight)
        ? midnight
        : recent;
    result.add({
      'id': 't$id-0',
      'employeeId': id,
      'start': start.toIso8601String(),
      'end': null,
      'breakMinutes': 0,
      'remote': index % 3 == 1,
      'note': '',
    });
  }
  return result;
}
