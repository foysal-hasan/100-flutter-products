import 'package:chatterbox/core/core.dart';

String ago(int minutes) =>
    DateTime.now().subtract(Duration(minutes: minutes)).toIso8601String();

/// (author id, minutes ago, text, extra fields)
typedef _Line = (String, int, String, Json);

Json _chat(
  String id,
  List<String> members,
  List<_Line> lines, {
  int unread = 0,
  Json extra = const {},
}) => {
  'id': id,
  'memberIds': members,
  'messages': [
    for (final (i, (author, minutes, text, fields)) in lines.indexed)
      {
        'id': '$id-$i',
        'authorId': author,
        'sentAt': ago(minutes),
        'text': text,
        'status': i >= lines.length - unread ? 'delivered' : 'read',
        ...fields,
      },
  ],
  ...extra,
};

Json _file(String kind, String label, String ref) => {
  'attachment': {'kind': kind, 'label': label, 'ref': ref},
};

const _day = 60 * 24;

final List<Json> mockChats = [
  _chat(
    'c0',
    ['p0'],
    [
      (
        'me',
        _day + 90,
        'Scouting went well. Three rooms with north light.',
        {},
      ),
      ('p0', _day + 84, 'North light! Send pictures immediately', {}),
      ('me', _day + 80, '', _file('photo', 'Room two, around noon', '4')),
      (
        'p0',
        _day + 78,
        'That is the one',
        {
          'reactions': {'me': 'love'},
        },
      ),
      ('p0', 34, 'Did you see the new studio space?', {}),
      (
        'me',
        30,
        'Yes! The light in there is incredible',
        {
          'reactions': {'p0': 'like'},
        },
      ),
      (
        'p0',
        12,
        '',
        _file('place', 'Halden Studio', '14 Mill Lane, 2nd floor'),
      ),
      ('p0', 9, 'Booked it for Thursday at ten', {'isStarred': true}),
      ('p0', 4, 'Bring the storyboard if it is ready', {'replyToId': 'c0-5'}),
    ],
    unread: 2,
    extra: {'isPinned': true, 'pinnedMessageId': 'c0-7'},
  ),
  _chat(
    'c1',
    ['p1', 'p2', 'p6', 'p11'],
    [
      ('p1', _day * 2, 'Theo created the group', {'isSystem': true}),
      (
        'p1',
        _day * 2 - 5,
        'Trail map is in the folder. 14 km, one steep bit.',
        {},
      ),
      (
        'me',
        _day * 2 - 20,
        'I can drive, room for three',
        {
          'reactions': {'p2': 'party', 'p6': 'like'},
        },
      ),
      (
        'p1',
        180,
        '',
        {
          'poll': {
            'question': 'When do we set off?',
            'options': [
              {
                'label': '07:30, beat the crowds',
                'voters': ['p1', 'p6'],
              },
              {
                'label': '09:00, like humans',
                'voters': ['p2', 'p11', 'me'],
              },
              {'label': '10:30, brunch first', 'voters': <String>[]},
            ],
          },
        },
      ),
      (
        'p2',
        95,
        'Nine it is. Bringing the big thermos',
        {
          'reactions': {'me': 'laugh', 'p11': 'laugh'},
        },
      ),
      ('p6', 40, '', _file('photo', 'Last time at the ridge', '1')),
      ('p11', 18, '@Alex can you bring the first-aid kit?', {}),
    ],
    unread: 1,
    extra: {
      'isGroup': true,
      'title': 'Weekend Hikers',
      'description': 'Slow walks, strong coffee. One hill a month.',
      'adminIds': ['p1', 'me'],
      'isPinned': true,
    },
  ),
  _chat(
    'c2',
    ['p2'],
    [
      ('me', 140, 'Draft two of the release notes is up', {}),
      ('p2', 71, 'Reading now', {}),
      ('p2', 58, 'They look great. One typo in the second list', {}),
      (
        'me',
        52,
        'Fixed, thank you. Shipping them at five',
        {'editedAt': ago(50)},
      ),
    ],
  ),
  _chat(
    'c3',
    ['p3'],
    [
      ('me', 130, 'Table for four at eight?', {}),
      ('p3', 101, 'Let me ask the kitchen', {}),
      ('p3', 95, 'Booked. Corner table!', {}),
    ],
    unread: 1,
  ),
  _chat(
    'c4',
    ['p4'],
    [
      ('p4', 260, 'How was the concert?', {}),
      ('me', 240, 'Unreal. They played for three hours', {}),
      (
        'p4',
        180,
        'Three! My hands hurt thinking about it',
        {'replyToId': 'c4-1'},
      ),
    ],
    extra: {'draft': 'Next time you are coming with'},
  ),
  _chat(
    'c5',
    ['p1'],
    [
      (
        'me',
        420,
        'Your bike is fixed',
        {
          'reactions': {'p1': 'party'},
        },
      ),
      ('me', 418, 'New chain, new cable, one mystery washer left over', {}),
      ('p1', 300, 'You are a legend', {}),
    ],
  ),
  _chat(
    'c6',
    ['p0', 'p4', 'p9'],
    [
      ('me', _day * 6, 'Alex created the group', {'isSystem': true}),
      ('p0', 760, 'Moodboard v3 is up', _file('photo', 'Moodboard v3', '6')),
      (
        'p9',
        742,
        'The second palette is the one',
        {
          'reactions': {'p0': 'love', 'me': 'love'},
        },
      ),
      ('me', 730, 'Agreed. Warm greys, one loud orange', {'isStarred': true}),
      ('p4', 720, '@all final call on type choices is Friday', {}),
    ],
    extra: {
      'isGroup': true,
      'title': 'Design Crew',
      'description': 'Halden rebrand. Decisions get starred.',
      'adminIds': ['me'],
      'pinnedMessageId': 'c6-3',
    },
  ),
  _chat(
    'c7',
    ['p5'],
    [
      ('p5', _day + 200, 'Recipe sent! 78 percent hydration, be brave', {}),
      ('me', _day + 60, 'Making it tonight', {}),
      (
        'p5',
        _day + 40,
        'Fold every thirty minutes. Set a timer.',
        {'isStarred': true},
      ),
    ],
  ),
  _chat(
    'c8',
    ['p6'],
    [
      ('p6', _day * 2 + 40, 'Chess rematch on Sunday?', {}),
      ('me', _day * 2 + 20, 'You are on', {}),
    ],
  ),
  _chat(
    'c9',
    ['p7'],
    [
      (
        'me',
        _day * 3 + 90,
        'Congrats on the new job!',
        {
          'reactions': {'p7': 'love'},
        },
      ),
      ('p7', _day * 3 + 30, 'Thank you so much! First week survived', {}),
      (
        'p7',
        _day * 3 + 28,
        '',
        _file('place', 'Kettle & Crumb', '3 Harbour Row'),
      ),
    ],
    extra: {'disappearAfterMinutes': _day * 7},
  ),
  _chat(
    'c10',
    ['p11', 'p12', 'p13', 'p3', 'p5'],
    [
      ('p12', _day * 4, 'Bin day moves to Wednesday this week', {}),
      ('p13', _day * 3, 'Found a grey cat near number 12, very chatty', {}),
      (
        'p5',
        _day + 300,
        'That is Biscuit. He lives at 9 and 11 and 14',
        {
          'reactions': {'p12': 'laugh', 'p3': 'laugh', 'me': 'laugh'},
        },
      ),
      ('p12', 610, 'Street lunch planning tonight at seven', {}),
      ('p3', 590, 'I will do rice for thirty', {}),
    ],
    unread: 2,
    extra: {
      'isGroup': true,
      'title': 'Riverside Neighbours',
      'description': 'Bins, cats and street lunches.',
      'adminIds': ['p12'],
    },
  ),
  _chat(
    'c11',
    ['p12'],
    [
      (
        'p12',
        _day * 5,
        'Frame is welded!',
        _file('photo', 'Cargo bike, day 9', '8'),
      ),
      ('me', _day * 5 - 30, 'It looks like a tiny ship', {}),
    ],
  ),
  _chat(
    'c12',
    ['p10'],
    [
      ('p10', _day * 9, 'Swell looks good on Saturday', {}),
      ('me', _day * 9 - 50, 'I will watch from the warm van', {}),
    ],
    extra: {'isArchived': true},
  ),
  _chat(
    'c13',
    ['p8', 'p9', 'p2'],
    [
      ('p8', _day * 16, 'Next book: something under 300 pages please', {}),
      ('p9', _day * 16 - 40, 'Seconded', {}),
    ],
    extra: {
      'isGroup': true,
      'title': 'Slow Book Club',
      'adminIds': ['p8'],
      'isArchived': true,
    },
  ),
  _chat(
    'c14',
    ['p15'],
    [
      (
        'p15',
        210,
        'Hi, Omar gave me your name. I run Studio 9 on Mill Lane.',
        {},
      ),
      ('p15', 208, 'We have a free kiln slot in January if you want it.', {}),
    ],
    unread: 2,
    extra: {'isRequest': true},
  ),
  _chat(
    'c15',
    ['p16'],
    [
      (
        'p16',
        _day + 500,
        'Hello! Would you write a short piece on film cameras for our spring issue?',
        {},
      ),
    ],
    unread: 1,
    extra: {'isRequest': true},
  ),
];
