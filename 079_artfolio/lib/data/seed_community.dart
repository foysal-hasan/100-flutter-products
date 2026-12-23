import 'package:artfolio/core/core.dart';

import 'seed_artworks.dart';

Json _artist(String id, String name, String city, int followers, String bio) =>
    {'id': id, 'name': name, 'city': city, 'followers': followers, 'bio': bio};

final List<Json> seedArtists = [
  _artist(
    'mara',
    'Mara Lindqvist',
    'Gothenburg',
    4120,
    'Circles, mostly. Former clock repairer.',
  ),
  _artist(
    'idris',
    'Idris Bello',
    'Ibadan',
    2870,
    'Painting water without touching it.',
  ),
  _artist(
    'clara',
    'Clara Voss',
    'Leipzig',
    3340,
    'Tiles, tenements and warm colours.',
  ),
  _artist(
    'noor',
    'Noor Hadley',
    'Bristol',
    1490,
    'Slow lines. I post on Sundays.',
  ),
  _artist(
    'teo',
    'Teo Marchetti',
    'Turin',
    5210,
    'High contrast, low patience.',
  ),
  _artist('aiko', 'Aiko Brandt', 'Kyoto', 2260, 'Gardens drawn by arithmetic.'),
  _artist(
    'sol',
    'Sol Ferreira',
    'Porto',
    980,
    'Mazes for people who like being lost.',
  ),
];

final List<Json> seedLikes = [
  for (final id in ['a5', 'a8', 'a15', 'a14', 'a2']) {'id': id},
];

final List<Json> seedFollows = [
  for (final id in ['mara', 'idris', 'aiko']) {'id': id},
];

Json _comment(
  String id,
  String artwork,
  String author,
  double daysAgo,
  String text,
) => {
  'id': id,
  'artworkId': artwork,
  'authorId': author,
  'createdAt': seedAgo(daysAgo),
  'text': text,
};

final List<Json> seedComments = [
  _comment(
    'q1',
    'm1',
    'clara',
    0.4,
    'That second band of orange is exactly right.',
  ),
  _comment(
    'q2',
    'm1',
    'noor',
    1.8,
    'I turned the lights off on this one. Hope you like it.',
  ),
  _comment('q3', 'm4', 'aiko', 5, 'What density is this? It breathes.'),
  _comment(
    'q4',
    'a1',
    'teo',
    1.1,
    'The gap at the lower left does all the work.',
  ),
  _comment('q5', 'a1', 'me', 1, 'I keep coming back to this one.'),
  _comment('q6', 'a8', 'mara', 0.9, 'Feels colder every time I look.'),
  _comment('q7', 'a15', 'sol', 8, 'Framed this at 70 cm. No regrets.'),
  _comment('q8', 'a14', 'clara', 3, 'The greens are so quiet.'),
];

final List<Json> seedFolios = [
  {
    'id': 'f1',
    'name': 'Night studies',
    'note': 'Dark grounds for the hallway.',
    'artworkIds': ['a5', 'a8', 'a15', 'a1', 'a16'],
  },
  {
    'id': 'f2',
    'name': 'Coastal',
    'note': 'Everything that sounds like water.',
    'artworkIds': ['a2', 'a17', 'a18', 'a4'],
  },
  {
    'id': 'f3',
    'name': 'Print candidates',
    'note': '',
    'artworkIds': ['a14', 'a20', 'a3'],
  },
];

Json _palette(String id, String name, List<int> inks, [bool mine = false]) => {
  'id': id,
  'name': name,
  'inks': inks,
  'isMine': mine,
};

final List<Json> seedPalettes = [
  _palette('p1', 'Riso Summer', [
    0xFFFDF6E3,
    0xFFFF6B4A,
    0xFF1B9AAA,
    0xFFFFC43D,
    0xFF2D3047,
  ]),
  _palette('p2', 'Clay and Ink', [
    0xFFEFE6DA,
    0xFFB5523B,
    0xFF33312E,
    0xFFD9A05B,
    0xFF6D7F6A,
  ]),
  _palette('p3', 'Harbour', [
    0xFF10222E,
    0xFF2F6F8F,
    0xFF9CC5D3,
    0xFFE8E2D0,
    0xFFE4572E,
  ]),
  _palette('p4', 'Mint Press', [
    0xFFF1F7F0,
    0xFF2A9D74,
    0xFF145C4A,
    0xFFA8D5BA,
    0xFFF08A7B,
  ]),
  _palette('p5', 'My balcony', [
    0xFFFFFBF2,
    0xFF5B8C5A,
    0xFFE3655B,
    0xFFCFD186,
    0xFF52414C,
  ], true),
];

final List<Json> seedExhibitions = [
  {
    'id': 'e1',
    'title': 'Dark Water',
    'statement':
        'Six works where the ground is heavier than the drawing. Start close, '
        'then step back.',
    'curatorId': 'idris',
    'wall': 0xFF23313A,
    'artworkIds': ['a8', 'a19', 'a17', 'a1', 'a5', 'a16'],
    'opensAt': seedAgo(6),
    'closesAt': seedAgo(-18),
  },
  {
    'id': 'e2',
    'title': 'Arithmetic Gardens',
    'statement': 'Flowers that were never planted, only counted.',
    'curatorId': 'aiko',
    'wall': 0xFFE4E7DC,
    'artworkIds': ['a14', 'a20', 'a15', 'm4', 'a7'],
    'opensAt': seedAgo(2),
    'closesAt': seedAgo(-25),
  },
  {
    'id': 'e3',
    'title': 'Corners',
    'statement': 'Tiles, mazes and the joy of a hard edge.',
    'curatorId': 'clara',
    'wall': 0xFFF0E3D6,
    'artworkIds': ['a3', 'a21', 'a11', 'a13'],
    'opensAt': seedAgo(-5),
    'closesAt': seedAgo(-35),
  },
  {
    'id': 'e4',
    'title': 'Before Coffee',
    'statement': 'My first wall: five works for a slow morning.',
    'curatorId': 'me',
    'wall': 0xFFF6EFE2,
    'artworkIds': ['m1', 'a9', 'a12', 'a18', 'a4'],
    'opensAt': seedAgo(30),
    'closesAt': seedAgo(3),
  },
];

final List<Json> seedChallenges = [
  {
    'id': 'c1',
    'title': 'Deep Blue',
    'brief':
        'Make something that feels like the last metre of light under water.',
    'endsAt': seedAgo(-1.6),
    'styles': ['orbits', 'flow', 'waves'],
    'hueFrom': 190,
    'hueTo': 260,
    'minimumContrast': 0.6,
    'maximumDensity': 1,
  },
  {
    'id': 'c3',
    'title': 'Almost Nothing',
    'brief': 'Say it with as few marks as you can.',
    'endsAt': seedAgo(-8.5),
    'styles': <String>[],
    'hueFrom': null,
    'hueTo': null,
    'minimumContrast': 0,
    'maximumDensity': 0.2,
  },
  {
    'id': 'c2',
    'title': 'Golden Hour',
    'brief': 'Warm light, long shadows, no blue anywhere.',
    'endsAt': seedAgo(5),
    'styles': <String>[],
    'hueFrom': 10,
    'hueTo': 60,
    'minimumContrast': 0,
    'maximumDensity': 1,
  },
];

Json _order(
  String id,
  String artwork,
  double daysAgo,
  String size,
  String paper,
  String frame,
  int cents, {
  int quantity = 1,
}) => {
  'id': id,
  'artworkId': artwork,
  'size': size,
  'paper': paper,
  'frame': frame,
  'quantity': quantity,
  'totalCents': cents,
  'placedAt': seedAgo(daysAgo),
  'recipient': 'Alex Morgan',
  'address': '14 Alder Court, Millbrook',
  'cancelledAt': null,
};

final List<Json> seedOrders = [
  _order('7k2m9q', 'a14', 3.5, 'medium', 'cotton', 'oak', 14150),
  _order('4d8x1v', 'a15', 19, 'large', 'matte', 'black', 18000),
  _order('2b5n7t', 'm4', 41, 'small', 'matte', 'none', 11550, quantity: 3),
];
