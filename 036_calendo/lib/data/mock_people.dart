import 'package:calendo/core/core.dart';

Json _contact(
  String id,
  String name,
  String role,
  List<(int weekday, int from, int to)> busy,
) => {
  'id': id,
  'name': name,
  'email': '$id@example.com',
  'role': role,
  'busy': [
    for (final (weekday, from, to) in busy)
      {'weekday': weekday, 'from': from * 60, 'to': to * 60},
  ],
};

final List<Json> mockContacts = [
  _contact('priya', 'Priya Raman', 'Engineering manager', [
    (1, 13, 15),
    (2, 9, 11),
    (3, 14, 16),
    (5, 9, 10),
  ]),
  _contact('marcus', 'Marcus Oduya', 'Backend engineer', [
    (1, 9, 10),
    (2, 13, 17),
    (4, 9, 12),
  ]),
  _contact('dana', 'Dana Whitlock', 'Product designer', [
    (1, 15, 17),
    (3, 9, 12),
    (4, 14, 15),
  ]),
  _contact('yusuf', 'Yusuf Kaplan', 'Commercial lead', [
    (2, 10, 12),
    (3, 13, 14),
    (5, 13, 17),
  ]),
  _contact('lena', 'Lena Fischer', 'Finance partner', [
    (1, 9, 12),
    (4, 13, 16),
  ]),
  _contact('imani', 'Imani Brooks', 'Friend', [(3, 9, 17)]),
  _contact('teo', 'Teo Marin', 'Friend', [(2, 9, 17), (4, 9, 17)]),
  _contact('noor', 'Noor Haddad', 'Friend', const []),
];

const List<Json> mockTemplates = [
  {
    'id': 't1',
    'title': 'Focus block',
    'calendarId': 'work',
    'minutes': 120,
    'location': '',
    'notes': 'Notifications off. One task only.',
  },
  {
    'id': 't2',
    'title': 'Coffee chat',
    'calendarId': 'social',
    'minutes': 45,
    'location': 'Fern & Fig',
    'notes': '',
  },
  {
    'id': 't3',
    'title': 'Gym',
    'calendarId': 'health',
    'minutes': 60,
    'location': 'Gravel Wall Gym',
    'notes': '',
  },
  {
    'id': 't4',
    'title': 'Client call',
    'calendarId': 'work',
    'minutes': 30,
    'location': 'Video call',
    'notes': 'Agenda, decisions, next steps.',
  },
];
