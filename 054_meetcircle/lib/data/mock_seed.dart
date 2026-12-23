import 'package:meetcircle/core/core.dart';

import 'mock_events.dart';

/// Demo records of every collection, dated relative to launch.
final MockSeed mockSeed = {
  'members': [
    {
      'id': 'me',
      'name': DemoAccount.name,
      'bio': 'New in town, saying yes to most things.',
      'area': 'oldTown',
      'interests': ['music', 'food', 'tech'],
    },
    for (final (id, name, bio, area, interests) in _members)
      {
        'id': id,
        'name': name,
        'bio': bio,
        'area': area,
        'interests': interests,
      },
  ],
  'events': mockEvents,
  'circles': [
    for (final (id, name, category, area, organizer, about, members, extra)
        in _circles)
      {
        'id': id,
        'name': name,
        'category': category,
        'area': area,
        'organizerId': organizer,
        'about': about,
        'memberIds': [organizer, ...members],
        ...extra,
      },
  ],
  'safety': [
    {
      'id': 'x0',
      'kind': 'block',
      'targetId': 'rex',
      'targetName': 'Rex Dalton',
      'createdAt': ago(60 * 24 * 30),
    },
  ],
};

const _members = [
  (
    'joel',
    'Joel Varga',
    'Runs The Low Room. 4,000 records.',
    'harbour',
    ['music'],
  ),
  (
    'mina',
    'Mina Osei',
    'Teaches people to fold things.',
    'oldTown',
    ['food', 'art'],
  ),
  ('petra', 'Petra Lang', 'Trail map collector.', 'heights', ['outdoors']),
  (
    'caleb',
    'Caleb Stone',
    'Will travel for noodles.',
    'oldTown',
    ['food', 'music'],
  ),
  ('yuki', 'Yuki Mori', 'Charcoal on everything.', 'canal', ['art']),
  (
    'farah',
    'Farah Aziz',
    'Solders for fun and profit.',
    'harbour',
    ['tech', 'games'],
  ),
  ('otis', 'Otis Bell', 'Owns too many meeples.', 'gardens', ['games']),
  ('nadia', 'Nadia Ruiz', 'Open mic regular, bad poet.', 'harbour', ['music']),
  ('liam', 'Liam Frost', 'Cold water, warm socks.', 'gardens', ['outdoors']),
  ('zoe', 'Zoe Carver', 'Chess, slowly.', 'gardens', ['games', 'food']),
  (
    'ines',
    'Ines Duarte',
    'Paints walls with permission.',
    'canal',
    ['art', 'outdoors'],
  ),
  (
    'hugo',
    'Hugo Lindt',
    'Half-finished apps, fully finished snacks.',
    'canal',
    ['tech', 'food'],
  ),
  ('rex', 'Rex Dalton', 'Networking expert.', 'oldTown', ['tech']),
];

final _circles =
    <(String, String, String, String, String, String, List<String>, Json)>[
      (
        'c0',
        'Side B Society',
        'music',
        'harbour',
        'joel',
        'We listen to whole records and talk between sides. No skipping.',
        ['me', 'nadia', 'caleb', 'mina', 'hugo'],
        const {},
      ),
      (
        'c1',
        'Half-Finished Club',
        'tech',
        'canal',
        'me',
        'Bring a project you have not finished. Leave with one less excuse.',
        ['farah', 'hugo', 'yuki', 'otis'],
        {
          'isPrivate': true,
          'question': 'What are you building?',
          'requests': [
            {
              'memberId': 'zoe',
              'at': ago(55),
              'note': 'A chess clock that insults you.',
            },
            {
              'memberId': 'liam',
              'at': ago(60 * 21),
              'note': 'Water temperature sensor for the lake.',
            },
          ],
        },
      ),
      (
        'c2',
        'Ridge Walkers',
        'outdoors',
        'heights',
        'petra',
        'A hill every other Sunday. Slowest walker sets the pace.',
        ['liam', 'ines', 'me', 'zoe'],
        const {},
      ),
      (
        'c3',
        'Five Plates',
        'food',
        'oldTown',
        'mina',
        'Cook together, eat together, wash up together.',
        ['caleb', 'zoe', 'hugo'],
        const {},
      ),
      (
        'c4',
        'Wall People',
        'art',
        'canal',
        'ines',
        'Murals, permits and a lot of masking tape.',
        ['yuki', 'mina'],
        {'isPrivate': true, 'question': 'Have you painted outdoors before?'},
      ),
      (
        'c5',
        'Table Four',
        'games',
        'gardens',
        'otis',
        'Four seats, one game, no phones.',
        ['zoe', 'farah'],
        const {},
      ),
    ];
