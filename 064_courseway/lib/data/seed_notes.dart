import 'package:courseway/core/core.dart';

import 'mock_seed.dart' show iso;

const _notes = [
  (
    'c1',
    2,
    1,
    true,
    'Loop over the items themselves. You rarely need to count indexes by '
        'hand.',
    'This is why my old scripts were so hard to read. Use enumerate when I '
        'really need the number.',
  ),
  ('c1', 1, 2, false, '', 'type(x) when something looks wrong. Do this first!'),
  (
    'c0',
    3,
    17,
    false,
    'Let every layer dry completely before the next one.',
    'Hair dryer works, but keep it far away or the paint moves.',
  ),
  (
    'c0',
    2,
    20,
    false,
    '',
    'Skies: wet everything, count to thirty, then paint.',
  ),
  (
    'c7',
    1,
    14,
    true,
    'Never accept a deal that is worse than your best alternative.',
    'Our alternative: the shared studio on Mill Street. Ask for the exact '
        'monthly price.',
  ),
  (
    'c7',
    4,
    8,
    false,
    '',
    'If you ..., then we ... Always the condition first.',
  ),
  ('c2', 1, 5, false, '', 'Always add ORDER BY. The order is not guaranteed.'),
  (
    'c5',
    1,
    7,
    false,
    '',
    'In for four, out for six. Tried it before the Monday meeting, worked.',
  ),
  ('c3', 1, 34, false, '', 'Squint test for the newsletter layout.'),
];

List<Json> seedNotes() => [
  for (final (i, n) in _notes.indexed)
    {
      'id': 'n$i',
      'courseId': n.$1,
      'lessonId': '${n.$1}-${n.$2}',
      'updatedAt': iso(n.$3, 18, 40),
      'pinned': n.$4,
      'quote': n.$5,
      'text': n.$6,
    },
];
