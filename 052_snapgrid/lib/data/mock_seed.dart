import 'package:snapgrid/core/core.dart';

import 'mock_posts.dart';

/// Demo records of every collection, dated relative to launch.
final MockSeed mockSeed = {
  'creators': [
    {
      'id': 'me',
      'name': DemoAccount.name,
      'handle': 'alex.frames',
      'bio': 'Film, trails and salt water. Prints on request.',
      'home': 'Port Lumen',
      'followers': 6480,
    },
    for (final (id, name, handle, bio, home, followers, extra) in _creators)
      {
        'id': id,
        'name': name,
        'handle': handle,
        'bio': bio,
        'home': home,
        'followers': followers,
        ...extra,
      },
  ],
  'posts': mockPosts,
  'drafts': [
    {
      'id': 'd0',
      'authorId': 'me',
      'photos': [
        photo('lake', 'mist', 5, {'contrast': -0.2, 'warmth': -0.2}),
        photo('forest', 'mist', 2),
      ],
      'postedAt': ago(60 * 9),
      'caption': 'Two hours of fog, ten minutes of this #lakelight',
      'place': 'Lake Orrin',
    },
  ],
  'stories': [
    _story('t0', 'isla', [
      ('dunes', 'dawn', 7, 'Packing up before the heat'),
      ('dunes', 'day', 3, 'Ridge line, 8 am'),
      ('dunes', 'dusk', 9, 'Goodnight, dunes'),
    ], 150),
    _story('t1', 'kenji', [
      ('peaks', 'night', 4, 'Summit push at 4 am'),
      ('peaks', 'dawn', 2, 'Made it'),
    ], 320),
    _story(
      't2',
      'freya',
      [('city', 'night', 6, 'Print night at the gallery')],
      410,
      {'audience': 'closeFriends'},
    ),
    _story('t3', 'tess', [
      ('ocean', 'day', 8, 'Tide pools with the kids'),
      ('ocean', 'mist', 2, 'Hello, crab'),
    ], 505),
    _story(
      't4',
      'dario',
      [('forest', 'dawn', 3, 'Roll 12 developed')],
      700,
      {'isSeen': true},
    ),
    _story(
      't5',
      'me',
      [('lake', 'dawn', 1, 'Coffee with a view')],
      190,
      {
        'viewerIds': ['isla', 'freya', 'tess', 'mateo', 'kenji'],
      },
    ),
    _story(
      'h0',
      'me',
      [
        ('peaks', 'day', 5, 'Elk Ridge, day one'),
        ('lake', 'dusk', 4, 'Camp two'),
      ],
      60 * 24 * 40,
      {'highlight': 'Elk Ridge'},
    ),
    _story(
      'h1',
      'me',
      [('ocean', 'dusk', 6, 'Coral Bay in October')],
      60 * 24 * 70,
      {'highlight': 'Coast'},
    ),
    _story(
      'h2',
      'me',
      [('city', 'dusk', 2, 'From the seventh floor')],
      60 * 24 * 95,
      {'highlight': 'Rooftops'},
    ),
  ],
  'albums': [
    {
      'id': 'saved',
      'name': 'All saved',
      'postIds': ['p1', 'p4', 'p9', 'p13', 'p6'],
    },
    {
      'id': 'a1',
      'name': 'Desert trip',
      'postIds': ['p4', 'p13'],
    },
    {
      'id': 'a2',
      'name': 'Print ideas',
      'postIds': ['p1', 'p9', 'p6'],
    },
  ],
  'safety': [
    {
      'id': 'x0',
      'kind': 'block',
      'targetId': 'bruno',
      'targetName': 'Bruno Vale',
      'createdAt': ago(60 * 24 * 20),
    },
    {
      'id': 'x1',
      'kind': 'mute',
      'targetId': 'sana',
      'targetName': 'Sana Iyer',
      'createdAt': ago(60 * 24 * 2),
      'until': ago(-60 * 24 * 5),
    },
  ],
};

Json _story(
  String id,
  String author,
  List<(String, String, int, String)> frames,
  int minutesAgo, [
  Json extra = const {},
]) => {
  'id': id,
  'authorId': author,
  'frames': [
    for (final (i, (scene, light, seed, text)) in frames.indexed)
      {
        'photo': photo(scene, light, seed),
        'at': ago(minutesAgo - i * 9),
        'text': text,
      },
  ],
  ...extra,
};

const _following = {'follow': 'following'};

final _creators = <(String, String, String, String, String, int, Json)>[
  (
    'isla',
    'Isla Moreno',
    'isla.moreno',
    'Sand in every lens.',
    'Red Basin',
    18420,
    {..._following, 'followsMeSince': ago(60 * 24 * 200)},
  ),
  (
    'kenji',
    'Kenji Arlo',
    'kenji.climbs',
    'Up early for the light.',
    'Mount Verra',
    9310,
    {..._following, 'followsMeSince': ago(60 * 24 * 90), 'isCloseFriend': true},
  ),
  (
    'freya',
    'Freya Holm',
    'freyaholm',
    'Neon and rain. Gallery rat.',
    'Port Lumen',
    27150,
    {..._following, 'followsMeSince': ago(60 * 24 * 60), 'isCloseFriend': true},
  ),
  (
    'dario',
    'Dario Conti',
    'dario.film',
    '35 mm only. No, really.',
    'Northgate',
    4120,
    _following,
  ),
  (
    'tess',
    'Tess Okafor',
    'tessbythesea',
    'Marine biologist with a camera.',
    'Selkie Point',
    12800,
    {..._following, 'followsMeSince': ago(60 * 26)},
  ),
  (
    'mateo',
    'Mateo Reyes',
    'mateo.woods',
    'Forest ranger, slow shutter.',
    'Hollow Pines',
    3260,
    {'followsMeSince': ago(60 * 5)},
  ),
  (
    'anouk',
    'Anouk Berg',
    'anoukberg',
    'Lakes at stupid o\'clock.',
    'Lake Orrin',
    8740,
    {'followsMeSince': ago(60 * 24 * 3)},
  ),
  (
    'silas',
    'Silas Wren',
    'silaswren',
    'Family album, mostly.',
    'Northgate',
    212,
    {'isPrivate': true, 'followsMeSince': ago(60 * 24 * 11)},
  ),
  (
    'mina',
    'Mina Castell',
    'minacastell',
    'Architecture and long lunches.',
    'Port Lumen',
    41300,
    const {},
  ),
  (
    'jory',
    'Jory Falk',
    'joryfalk',
    'Winter person.',
    'Elk Ridge',
    5630,
    const {},
  ),
  (
    'sana',
    'Sana Iyer',
    'sana.daily',
    'One photo a day since 2019.',
    'Coral Bay',
    15900,
    _following,
  ),
  (
    'noor',
    'Noor Haddad',
    'noor.haddad',
    'Friends only, sorry!',
    'Red Basin',
    640,
    {'isPrivate': true, 'follow': 'requested'},
  ),
  ('bruno', 'Bruno Vale', 'brunovale', 'Growth tips daily', '', 990, const {}),
];
