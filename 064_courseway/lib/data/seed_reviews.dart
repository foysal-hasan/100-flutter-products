import 'package:courseway/core/core.dart';

import 'mock_seed.dart' show iso;

const _reviews = [
  (
    'c0',
    'Theo Lindqvist',
    5,
    9,
    'First class that explained why my washes failed, not just how to copy one.',
  ),
  (
    'c0',
    'Hana Mori',
    5,
    25,
    'Short lessons, and the lemon turned out better than expected.',
  ),
  (
    'c0',
    'Lukas Brandt',
    4,
    40,
    'I would have liked a lesson about colour mixing too.',
  ),
  (
    'c1',
    'Petra Novell',
    5,
    3,
    'Finally understood dictionaries. The examples are small enough to type.',
  ),
  ('c1', 'Grace Tan', 5, 16, 'Clear and honest about the confusing parts.'),
  (
    'c1',
    'Omar Beckett',
    4,
    28,
    'Good start. Files and modules would be a nice addition.',
  ),
  ('c1', 'Sana Whitlock', 5, 44, 'I use the shopping list script every week.'),
  (
    'c2',
    'Elena Marchetti',
    5,
    12,
    'The part about LEFT JOIN alone was worth it.',
  ),
  ('c2', 'Sami Haddad', 4, 19, 'Dense, but you can reread everything quickly.'),
  ('c3', 'Ines Marlowe', 5, 18, 'My slides look calmer now.'),
  (
    'c3',
    'Alex Morgan',
    4,
    25,
    'Practical rules without dogma. The squint test stuck with me.',
  ),
  ('c3', 'Rory Tamm', 4, 37, 'More examples for small screens, please.'),
  (
    'c4',
    'Mirela Kovan',
    5,
    6,
    'Went outside at noon and still came home with good portraits.',
  ),
  (
    'c4',
    'Noor Halvorsen',
    4,
    31,
    'Exposure explained by side effects is a great idea.',
  ),
  (
    'c5',
    'Jonas Abara',
    5,
    10,
    'Calm, kind and useful. The pauses exercise works.',
  ),
  ('c5', 'Priya Lowell', 4, 22, 'Helped me through a wedding speech.'),
  (
    'c6',
    'Caleb Renner',
    5,
    7,
    'I found out we had five months, not nine. Better now than later.',
  ),
  ('c6', 'Leo Santic', 4, 35, 'Straight to the point.'),
  (
    'c7',
    'Amara Lisle',
    5,
    13,
    'Used the first lesson for my rent and it paid for a holiday.',
  ),
  ('c7', 'Diego Farrow', 4, 27, 'The trading lesson should be longer.'),
];

List<Json> seedReviews() => [
  for (final (i, r) in _reviews.indexed)
    {
      'id': 'rev$i',
      'courseId': r.$1,
      'author': r.$2,
      'rating': r.$3,
      'at': iso(r.$4, 12),
      'text': r.$5,
    },
];
