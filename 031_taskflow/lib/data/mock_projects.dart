import 'package:taskflow/core/core.dart';

/// ISO time [day] days from today.
String mockTime(int day, [int hour = 0, int minute = 0]) {
  final now = DateTime.now();
  return DateTime(
    now.year,
    now.month,
    now.day + day,
    hour,
    minute,
  ).toIso8601String();
}

final List<Json> mockProjects = [
  {
    'id': 'p1',
    'name': 'Website relaunch',
    'color': 0xFF4F46E5,
    'goal': 'New marketing site live, with redirects and analytics in place.',
    'sections': ['Design', 'Build', 'Launch'],
    'deadline': mockTime(6),
    'archived': false,
  },
  {
    'id': 'p2',
    'name': 'Mobile app v2',
    'color': 0xFF0D9488,
    'goal': 'Ship offline mode and the new onboarding to all users.',
    'sections': ['Engineering', 'Release'],
    'deadline': mockTime(24),
    'archived': false,
  },
  {'id': 'p3', 'name': 'Home', 'color': 0xFFEA580C},
  {
    'id': 'p4',
    'name': 'Learning',
    'color': 0xFFC026D3,
    'goal': 'One chapter and one course module each week.',
  },
  {
    'id': 'p5',
    'name': 'Lisbon offsite',
    'color': 0xFF2563EB,
    'goal': 'Three days, twelve people, one shared plan for the year.',
    'sections': ['Travel', 'Agenda'],
    'deadline': mockTime(40),
  },
  {
    'id': 'p6',
    'name': 'Studio move',
    'color': 0xFF64748B,
    'goal': 'Everything unpacked and the old lease closed.',
    'deadline': mockTime(-20),
    'archived': true,
  },
];

final List<Json> mockLabels = [
  {'id': 'l1', 'name': 'Deep work', 'color': 0xFF7C3AED},
  {'id': 'l2', 'name': 'Calls', 'color': 0xFF0284C7},
  {'id': 'l3', 'name': 'Errands', 'color': 0xFFD97706},
  {'id': 'l4', 'name': 'Waiting', 'color': 0xFF64748B},
  {'id': 'l5', 'name': 'Quick win', 'color': 0xFF16A34A},
];

final List<Json> mockFilters = [
  {
    'id': 'f1',
    'name': 'High priority this week',
    'window': 'week',
    'priorities': ['high'],
    'sort': 'due',
  },
  {
    'id': 'f2',
    'name': 'Ten-minute wins',
    'window': 'any',
    'labelIds': ['l5'],
    'sort': 'priority',
  },
  {'id': 'f3', 'name': 'Someday', 'window': 'none', 'sort': 'newest'},
];
