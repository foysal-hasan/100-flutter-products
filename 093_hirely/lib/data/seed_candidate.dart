import 'package:hirely/core/core.dart';

import 'mock_seed.dart';

final List<Json> seedProfile = [
  {
    'id': 'me',
    'headline': 'Mobile engineer, six years of Flutter and Android',
    'location': 'Lisbon',
    'about':
        'I build calm, fast apps for people who are not in the mood for software. Most recently a delivery app used by 4,000 couriers.',
    'skills': [
      'Flutter',
      'Dart',
      'Kotlin',
      'REST APIs',
      'CI/CD',
      'Accessibility',
      'SQLite',
      'Figma',
    ],
    'education': 'BSc Computer Science, Harbour University',
    'desiredSalary': 90,
    'openToRemote': true,
    'experience': [
      {
        'id': 'e1',
        'title': 'Mobile Engineer',
        'company': 'Swiftbox Delivery',
        'start': seedAgo(365 * 3.2),
        'end': null,
        'summary':
            'Rebuilt the courier app in Flutter and cut its crash rate from 2.1% to 0.2%.',
      },
      {
        'id': 'e2',
        'title': 'Android Developer',
        'company': 'Pinemark Studio',
        'start': seedAgo(365 * 6.4),
        'end': seedAgo(365 * 3.3),
        'summary': 'Client apps for museums, radio and public transport.',
      },
    ],
  },
];

Json _event(num days, String text, {bool note = false}) => {
  'at': seedAgo(days),
  'text': text,
  'isNote': note,
};

Json _application(
  String id,
  String job,
  String status,
  List<Json> events, {
  Json? offer,
}) => {
  'id': id,
  'jobId': job,
  'date': events.first['at'],
  'status': status,
  'documentId': 'd1',
  'letter':
      'I have followed your work for a while, and this role is close to what I do best.',
  'answers': {'When could you start?': 'Eight weeks after signing'},
  'events': events,
  'offer': offer,
};

final List<Json> seedApplications = [
  _application('a1', 'j4', 'interview', [
    _event(16, 'Applied'),
    _event(12, 'In review'),
    _event(5, 'Interview'),
    _event(
      4.5,
      'Sofia said the team moves from Java to Go this year.',
      note: true,
    ),
  ]),
  _application('a2', 'j7', 'reviewing', [
    _event(11, 'Applied'),
    _event(9, 'In review'),
  ]),
  _application('a3', 'j11', 'rejected', [
    _event(28, 'Applied'),
    _event(24, 'In review'),
    _event(15, 'Not selected'),
  ]),
  _application(
    'a4',
    'j16',
    'offer',
    [
      _event(9, 'Applied'),
      _event(8, 'In review'),
      _event(6, 'Interview'),
      _event(1.2, 'Offer received'),
    ],
    offer: {
      'base': 92,
      'bonusPercent': 5,
      'holidays': 28,
      'officeDays': 0,
      'replyBy': seedAgo(-6),
    },
  ),
  _application(
    'a5',
    'j1',
    'offer',
    [
      _event(10, 'Applied'),
      _event(8, 'In review'),
      _event(4, 'Interview'),
      _event(0.3, 'Offer received'),
    ],
    offer: {
      'base': 98,
      'bonusPercent': 8,
      'holidays': 25,
      'officeDays': 1,
      'replyBy': seedAgo(-4),
    },
  ),
  _application('a6', 'j9', 'applied', [_event(5, 'Applied')]),
  _application('a7', 'j13', 'withdrawn', [
    _event(4, 'Applied'),
    _event(2, 'Withdrawn'),
  ]),
];

String _at(int days, int hour, [int minute = 0]) {
  final now = DateTime.now();
  return DateTime(
    now.year,
    now.month,
    now.day + days,
    hour,
    minute,
  ).toIso8601String();
}

final List<Json> seedInterviews = [
  {
    'id': 'i1',
    'applicationId': 'a1',
    'kind': 'video',
    'start': _at(1, 14, 30),
    'minutes': 60,
    'place': 'meet.example.com/parcelwise',
    'done': [0, 1],
  },
  {
    'id': 'i2',
    'applicationId': 'a1',
    'kind': 'phone',
    'start': _at(-4, 11),
    'minutes': 30,
    'place': '+49 555 0142',
    'done': [0, 1, 2, 3, 4],
  },
  {
    'id': 'i3',
    'applicationId': 'a4',
    'kind': 'onsite',
    'start': _at(-5, 10),
    'minutes': 120,
    'place': 'Harbour Road 12, Rotterdam',
    'done': [0, 1, 2, 3, 4],
  },
];

final List<Json> seedDocuments = [
  {
    'id': 'd1',
    'kind': 'cv',
    'name': 'Mobile engineer CV',
    'updated': seedAgo(20),
    'body':
        'Mobile engineer with six years of experience in Flutter and Android.\n\nSwiftbox Delivery: rebuilt the courier app, used by 4,000 people every day. Crash rate from 2.1% to 0.2%.\n\nPinemark Studio: client apps for museums, radio and public transport.\n\nSkills: Flutter, Dart, Kotlin, REST APIs, CI/CD, accessibility.',
  },
  {
    'id': 'd2',
    'kind': 'cv',
    'name': 'Team lead CV',
    'updated': seedAgo(48),
    'body':
        'Engineer and mentor. Led a team of four, introduced weekly pairing and halved review time.',
  },
  {
    'id': 'd3',
    'kind': 'letter',
    'name': 'Short and direct',
    'updated': seedAgo(12),
    'body':
        'Hello {company} team,\n\nThe {role} position is close to what I do best: building calm, fast mobile apps. In my current job I rebuilt an app that 4,000 couriers rely on every day.\n\nI would love to hear what your next year looks like.\n\nBest wishes,\n{name}',
  },
];

Json _message(num days, String text, {bool mine = false}) => {
  'text': text,
  'at': _at(-days.ceil(), 9 + ((days.ceil() - days) * 10).round(), 12),
  'mine': mine,
};

final List<Json> seedConversations = [
  {
    'id': 'c1',
    'jobId': 'j4',
    'person': 'Sofia Brandt',
    'title': 'Recruiter, Parcelwise',
    'unread': 1,
    'messages': [
      _message(
        5,
        'Hi Alex, the team enjoyed your phone call. Could you talk to two engineers next?',
      ),
      _message(4.9, 'Gladly. Afternoons work best for me.', mine: true),
      _message(
        4.8,
        'Perfect, I have booked an hour. It will be about system design, no live coding.',
      ),
      _message(
        0.1,
        'Quick reminder about tomorrow. Do you need anything from us before then?',
      ),
    ],
  },
  {
    'id': 'c2',
    'jobId': 'j1',
    'person': 'Duarte Reis',
    'title': 'Head of Mobile, Kestrel Pay',
    'unread': 1,
    'messages': [
      _message(
        0.7,
        'Thanks for your time today. Your point about offline payments stayed with me.',
      ),
      _message(
        0.6,
        'Same here, I liked how honest you were about the old terminals.',
        mine: true,
      ),
      _message(
        0.3,
        'We would like you to join us. The offer is in your application.',
      ),
    ],
  },
  {
    'id': 'c3',
    'jobId': 'j16',
    'person': 'Femke Jansen',
    'title': 'Talent Partner, Tidewater Energy',
    'unread': 0,
    'messages': [
      _message(6, 'Bring sturdy shoes for the site visit.'),
      _message(5.9, 'Packed and ready.', mine: true),
      _message(1.2, 'Good news: the offer is out. Take your time to compare.'),
      _message(
        1.1,
        'Thank you Femke. You will hear from me this week.',
        mine: true,
      ),
    ],
  },
];
