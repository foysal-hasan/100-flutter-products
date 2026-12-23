import 'package:staffly/core/core.dart';

import '../domain/onboarding.dart';
import 'seed_leave.dart';
import 'seed_people.dart';

/// Midnight [offset] days from today.
String seedDay(int offset) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + offset).toIso8601String();
}

String _ago(num days) => DateTime.now()
    .subtract(Duration(minutes: (days * 1440).round()))
    .toIso8601String();

Json _onboarding(String employee, int started, Set<int> done) => {
  'id': 'o-$employee',
  'employeeId': employee,
  'startDate': seedDay(-started),
  'tasks': [
    for (final (i, t) in onboardingTemplate.indexed)
      {
        'title': t.title,
        'owner': t.owner.name,
        'day': t.day,
        'doneAt': done.contains(i) ? seedDay(t.day - started) : null,
        'doneBy': done.contains(i) ? 'Adaeze Nwosu' : '',
      },
  ],
};

Json _document(String employee, String name, int added, [int? expires]) => {
  'id': 'd-$employee-$added',
  'employeeId': employee,
  'name': name,
  'added': seedDay(-added),
  'expires': expires == null ? null : seedDay(expires),
};

Json _news(
  String id,
  String title,
  String body,
  String author,
  num days,
  List<String> readBy, {
  bool pinned = false,
}) => {
  'id': id,
  'title': title,
  'body': body,
  'author': author,
  'at': _ago(days),
  'isPinned': pinned,
  'readBy': readBy,
};

Json _audit(num days, String area, String actor, String summary) => {
  'id': 'h$days',
  'area': area,
  'actor': actor,
  'summary': summary,
  'at': _ago(days),
};

final MockSeed mockSeed = {
  'employees': seedEmployees,
  'leave': seedLeave,
  'time_entries': seedTime(),
  'holidays': [
    for (final year in [DateTime.now().year, DateTime.now().year + 1])
      for (final (month, day, name) in const [
        (1, 1, 'New Year’s Day'),
        (5, 1, 'Labour Day'),
        (12, 25, 'Christmas Day'),
        (12, 26, 'Boxing Day'),
      ])
        {
          'id': 'h$year-$month-$day',
          'date': DateTime(year, month, day).toIso8601String(),
          'name': name,
        },
  ],
  'onboarding': [
    _onboarding('e13', 9, {0, 1, 2, 3}),
    _onboarding('e11', 45, {0, 1, 2, 3, 4, 5}),
    _onboarding('e5', 95, {0, 1, 2, 3, 4, 5, 6}),
  ],
  'documents': [
    _document('me', 'Employment contract', 1450),
    _document('me', 'First aid certificate', 700, 21),
    _document('e2', 'Employment contract', 540),
    _document('e2', 'Work permit', 520, 12),
    _document('e12', 'Security clearance', 300, 65),
    _document('e13', 'Employment contract', 16),
    _document('e8', 'Fire warden certificate', 730, -3),
    _document('e4', 'Employment contract', 980),
  ],
  'announcements': [
    _news(
      'n1',
      'Office closed between the holidays',
      'The Bristol office stays closed on public holidays and the days in between are quiet days. If you need access to the building, tell Greta by the end of the week.\n\nPlease set your status and hand over anything urgent before you leave.',
      'Greta Olsen',
      1,
      ['e1', 'e2', 'e3', 'e8', 'e10'],
      pinned: true,
    ),
    _news(
      'n2',
      'Welcome Owen Blyth',
      'Owen joined the engineering team this month as a junior engineer. He climbs, bakes and asks excellent questions. Say hello when you meet him at the coffee machine.',
      'Adaeze Nwosu',
      8,
      ['me', 'e1', 'e2', 'e3', 'e4', 'e12', 'e10'],
    ),
    _news(
      'n3',
      'Learning budget for next year',
      'Everyone can spend 1,200 on courses, books and conferences next year. Talk to your manager about what would help you most and send the plan to the People team.',
      'Adaeze Nwosu',
      15,
      ['me', 'e1', 'e4', 'e5', 'e6', 'e7', 'e8', 'e10', 'e11', 'e12'],
    ),
  ],
  'audit': [
    _audit(0.8, 'Leave', 'Zahra Karim', 'Approved sick leave of Ruth Adeyemi'),
    _audit(2, 'Leave', 'Alex Morgan', 'Approved annual leave of Sunniva Dahl'),
    _audit(3, 'Leave', 'Adaeze Nwosu', 'Rejected annual leave of Callum Reyes'),
    _audit(
      4,
      'Documents',
      'Adaeze Nwosu',
      'Added Employment contract for Owen Blyth',
    ),
    _audit(
      7,
      'Onboarding',
      'Adaeze Nwosu',
      'Completed "Welcome tour and team lunch" for Owen Blyth',
    ),
    _audit(9, 'People', 'Adaeze Nwosu', 'Added Owen Blyth'),
    _audit(12, 'Time', 'Alex Morgan', 'Corrected a time entry of Noor Haddad'),
    _audit(18, 'People', 'Adaeze Nwosu', 'Changed the manager of Owen Blyth'),
    _audit(
      21,
      'Settings',
      'Adaeze Nwosu',
      'Added the public holidays of next year',
    ),
  ],
};
