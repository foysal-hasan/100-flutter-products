import 'package:chatterbox/core/core.dart';

import 'mock_chats.dart';

/// Demo records of every collection, dated relative to launch.
final MockSeed mockSeed = {
  'contacts': [
    for (final (i, (name, handle, about)) in _contacts.indexed)
      {
        'id': 'p$i',
        'name': name,
        'handle': handle,
        'about': about,
        'isOnline': i < 12 && i % 3 != 2,
        'lastSeen': ago(25 + i * i * 37),
        'isFavorite': i == 0 || i == 3,
        'isSaved': i < 15,
        if (i == 0) 'note': 'Birthday 4 March. Likes grainy film.',
      },
  ],
  'conversations': mockChats,
  'scheduled': [
    {
      'id': 's0',
      'chatId': 'c1',
      'text': 'Meeting at the north car park. Bring layers!',
      'sendAt': _at(1, 7),
    },
    {
      'id': 's1',
      'chatId': 'c7',
      'text': 'Happy bake day! How did the rye turn out?',
      'sendAt': _at(2, 10),
    },
    {
      'id': 's2',
      'chatId': 'c2',
      'text': 'Reminder: retro notes are due before lunch.',
      'sendAt': _at(4, 9),
    },
  ],
  'safety': [
    {
      'id': 'x0',
      'kind': 'block',
      'targetId': 'p14',
      'targetName': 'Dex Calloway',
      'createdAt': ago(60 * 24 * 12),
    },
    {
      'id': 'x1',
      'kind': 'mute',
      'targetId': 'c10',
      'targetName': 'Riverside Neighbours',
      'createdAt': ago(60 * 24 * 3),
    },
    {
      'id': 'x2',
      'kind': 'report',
      'targetId': 'p14',
      'targetName': 'Dex Calloway',
      'createdAt': ago(60 * 24 * 12),
      'reason': 'spam',
      'note': 'Kept sending investment links.',
    },
  ],
};

String _at(int days, int hour) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + days, hour).toIso8601String();
}

const _contacts = [
  ('Maya Lindqvist', 'maya.film', 'Shooting film, mostly'),
  ('Theo Marsh', 'theomarsh', 'Out on a trail'),
  ('Priya Nair', 'priya_n', 'In a meeting until 3'),
  ('Omar Haddad', 'omar.cooks', 'Will cook for friends'),
  ('Lena Fischer', 'lenaplays', 'At the piano'),
  ('Sofia Marin', 'sofiabakes', 'Testing sourdough no. 42'),
  ('Jonas Beck', 'knightf3', 'Knight to f3'),
  ('Amara Cole', 'amaracole', 'New city, new coffee shop'),
  ('Ravi Menon', 'ravireads', 'Reading, reply later'),
  ('Elise Fontaine', 'elise.f', 'Available'),
  ('Hugo Tanaka', 'hugosurfs', 'Learning to surf'),
  ('Nadia Petrov', 'nadia.p', 'Allotment season'),
  ('Caleb Osei', 'calebosei', 'Building a cargo bike'),
  ('Ingrid Solberg', 'ingrids', 'Night shifts this week'),
  ('Dex Calloway', 'dexdeals', 'DM for opportunities'),
  ('Tomas Rivera', 'tomasr', 'Potter, Studio 9'),
  ('Wren Abbott', 'wrenwrites', 'Editor at Little Harbour'),
];
