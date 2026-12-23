import 'package:threadly/core/core.dart';

import 'mock_notes.dart';

/// Demo records of every collection, dated relative to launch.
final MockSeed mockSeed = {
  'writers': [
    {
      'id': 'me',
      'name': DemoAccount.name,
      'handle': 'alexmorgan',
      'bio': 'Technical writer. Collects margins and footnotes.',
      'link': 'alexmorgan.example',
      'followers': 1830,
      'joinedAt': ago(60 * 24 * 420),
    },
    for (final (id, name, handle, bio, followers, followed, since) in _writers)
      {
        'id': id,
        'name': name,
        'handle': handle,
        'bio': bio,
        'followers': followers,
        'isFollowed': followed,
        'followsMeSince': since == null ? null : ago(since),
        'joinedAt': ago(60 * 24 * (200 + followers % 900)),
      },
  ],
  'notes': mockNotes,
  'circles': [
    {
      'id': 'l0',
      'name': 'Makers',
      'about': 'People who ship and say how it went.',
      'memberIds': ['milo', 'bram', 'vera', 'tobias'],
      'isPinned': true,
    },
    {
      'id': 'l1',
      'name': 'Book people',
      'about': 'Slow reading, long opinions.',
      'memberIds': ['noor', 'imani', 'ines'],
      'isPinned': false,
    },
  ],
  'drafts': [
    {
      'id': 'd0',
      'parts': [
        'Things I learned from deleting half of our documentation, a thread.',
        'Nobody noticed for eleven days. That is the whole first lesson.',
        'Lesson two:',
      ],
      'savedAt': ago(60 * 20),
    },
    {
      'id': 'd1',
      'parts': ['A footnote is a door left open for'],
      'savedAt': ago(60 * 70),
    },
  ],
  'safety': [
    {
      'id': 'x0',
      'kind': 'block',
      'targetId': 'gus',
      'targetName': 'Gus Marlowe',
      'createdAt': ago(60 * 24 * 15),
    },
  ],
};

const _day = 60 * 24;

/// id, name, handle, bio, followers, followed by the user, followed since.
const _writers = <(String, String, String, String, int, bool, int?)>[
  (
    'milo',
    'Milo Hart',
    'milohart',
    'Deletes code for a living.',
    5210,
    true,
    _day * 300,
  ),
  (
    'suki',
    'Suki Tamura',
    'sukitype',
    'Type designer. Kerning is a love language.',
    14200,
    true,
    _day * 120,
  ),
  (
    'ines',
    'Ines Duarte',
    'inesduarte',
    'Bakeries, bridges, small observations.',
    3870,
    true,
    _day * 45,
  ),
  (
    'bram',
    'Bram Kessel',
    'bramkessel',
    'Three small products, zero landing pages.',
    8640,
    true,
    null,
  ),
  (
    'noor',
    'Noor Aziz',
    'noorreads',
    'Night trains and lighthouse histories.',
    2950,
    true,
    _day * 9,
  ),
  (
    'vera',
    'Vera Lindholm',
    'veralind',
    'Runs a two-person hardware studio.',
    11800,
    false,
    _day * 2,
  ),
  (
    'tobias',
    'Tobias Reyes',
    'tobiasreyes',
    'Databases, sourdough, disappointment.',
    1720,
    false,
    60 * 6,
  ),
  (
    'imani',
    'Imani Brooks',
    'imanib',
    'Editor. I will cut your first paragraph.',
    22400,
    false,
    null,
  ),
  (
    'lior',
    'Lior Katz',
    'liorkatz',
    'Teaches statistics to people who hate it.',
    9150,
    false,
    null,
  ),
  ('gus', 'Gus Marlowe', 'gusgrowth', '10x everything', 640, false, null),
];
