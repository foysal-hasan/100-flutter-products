import 'package:meetly/core/core.dart';

import 'seed_meetings.dart';

const List<Json> _people = [
  {
    'id': 'nadia',
    'name': 'Nadia Brandt',
    'role': 'Head of product',
    'email': 'nadia@fernhill.example',
  },
  {
    'id': 'owen',
    'name': 'Owen Achebe',
    'role': 'Engineering lead',
    'email': 'owen@fernhill.example',
  },
  {
    'id': 'lucia',
    'name': 'Lucia Moretti',
    'role': 'Design lead',
    'email': 'lucia@fernhill.example',
  },
  {
    'id': 'kenji',
    'name': 'Kenji Sato',
    'role': 'Data analyst',
    'email': 'kenji@fernhill.example',
  },
  {
    'id': 'freya',
    'name': 'Freya Lind',
    'role': 'Operations',
    'email': 'freya@fernhill.example',
  },
  {
    'id': 'tomas',
    'name': 'Tomas Reyes',
    'role': 'Finance partner',
    'email': 'tomas@fernhill.example',
  },
  {
    'id': 'amara',
    'name': 'Amara Osei',
    'role': 'People and hiring',
    'email': 'amara@fernhill.example',
  },
  {
    'id': 'jonas',
    'name': 'Jonas Weir',
    'role': 'Partner manager',
    'email': 'jonas@fernhill.example',
  },
];

DateTime _at(int days, double hour) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + days, 0, (hour * 60).round());
}

/// Moves weekend dates to the Friday before or the Monday after.
DateTime _workday(DateTime date, {required bool back}) {
  var day = date;
  while (day.weekday > DateTime.friday) {
    day = DateTime(
      day.year,
      day.month,
      day.day + (back ? -1 : 1),
      day.hour,
      day.minute,
    );
  }
  return day;
}

Json _build(SeedMeeting m) {
  final start = _workday(_at(m.day, m.hour), back: m.day < 0);
  final closed = m.day < 0 && !m.leftOpen;
  return {
    'id': m.id,
    'title': m.title,
    'start': start.toIso8601String(),
    'minutes': m.minutes,
    'attendees': m.people,
    'place': m.place,
    'purpose': m.purpose,
    'notes': m.notes,
    'parked': m.parked,
    'seriesId': m.series,
    'startedAt': closed ? start.toIso8601String() : null,
    'endedAt': closed
        ? start.add(Duration(minutes: m.minutes + m.overrun)).toIso8601String()
        : null,
    'rating': closed ? m.rating : 0,
    'agenda': [
      for (final (i, (text, minutes, owner, notes)) in m.agenda.indexed)
        {
          'id': '${m.id}-t$i',
          'text': text,
          'minutes': minutes,
          'ownerId': owner,
          'notes': notes,
          'done': closed,
          'secondsSpent': closed
              ? minutes * 60 + (i == 0 ? m.overrun * 60 : 0)
              : 0,
        },
    ],
    'decisions': [
      for (final (i, (text, reason, owner)) in m.decisions.indexed)
        {
          'id': '${m.id}-d$i',
          'text': text,
          'reason': reason,
          'ownerId': owner,
          'replacedBy': m.replacedBy,
        },
    ],
    'actions': [
      for (final (i, (text, owner, due, done, urgent)) in m.actions.indexed)
        {
          'id': '${m.id}-a$i',
          'text': text,
          'ownerId': owner,
          'due': _at(due, 17).toIso8601String(),
          'completedAt': done == null ? null : _at(done, 16).toIso8601String(),
          'urgent': urgent,
        },
    ],
  };
}

final MockSeed mockSeed = {
  'people': _people,
  'meetings': seedMeetings.map(_build).toList(),
  'templates': const [
    {
      'id': 't1',
      'name': 'One-to-one',
      'purpose': 'Make space for what the week leaves no room for',
      'topics': [
        {'text': 'How are you, really?', 'minutes': 10},
        {'text': 'What is in your way?', 'minutes': 10},
        {'text': 'Growth and feedback', 'minutes': 10},
      ],
    },
    {
      'id': 't2',
      'name': 'Weekly team sync',
      'purpose': 'Agree on the three things that matter this week',
      'topics': [
        {'text': 'Numbers', 'minutes': 5},
        {'text': 'Last week’s actions', 'minutes': 10},
        {'text': 'Blockers', 'minutes': 15},
        {'text': 'This week’s focus', 'minutes': 10},
      ],
    },
    {
      'id': 't3',
      'name': 'Retrospective',
      'purpose': 'Leave with one change we will really make',
      'topics': [
        {'text': 'What went well', 'minutes': 10},
        {'text': 'What did not', 'minutes': 15},
        {'text': 'Pick one change', 'minutes': 15},
      ],
    },
    {
      'id': 't4',
      'name': 'Decision meeting',
      'purpose': 'End with a decision and an owner',
      'topics': [
        {'text': 'The question', 'minutes': 5},
        {'text': 'Options and trade-offs', 'minutes': 20},
        {'text': 'Decide', 'minutes': 10},
        {'text': 'Who tells whom', 'minutes': 5},
      ],
    },
  ],
};
