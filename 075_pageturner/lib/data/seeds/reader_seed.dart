import 'package:pageturner/core/core.dart';

import 'catalog_seed.dart';

DateTime _day(int daysAgo) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - daysAgo, 21);
}

String _chapter(String book, int chapter) =>
    ((catalogSeed.firstWhere((b) => b['id'] == book)['chapters']
                as List<dynamic>)[chapter]
            as Json)['text']
        as String;

/// Position of [phrase] in a chapter. Seeds quote the text, so they stay
/// correct when it changes.
int _at(String book, int chapter, String phrase) {
  final at = _chapter(book, chapter).indexOf(phrase);
  assert(at >= 0, 'Seed phrase not found: $phrase');
  return at;
}

Json _progress(
  String book,
  int chapter,
  String phrase,
  int daysAgo, {
  bool finished = false,
}) => {
  'id': book,
  'chapter': chapter,
  'offset': _at(book, chapter, phrase),
  'furthestChapter': chapter,
  'furthestOffset': finished
      ? _chapter(book, chapter).length
      : _at(book, chapter, phrase),
  'lastReadAt': _day(daysAgo).toIso8601String(),
  'finishedAt': finished ? _day(daysAgo).toIso8601String() : null,
};

final List<Json> progressSeed = [
  _progress('b0', 1, 'Maren thought of her brother', 1),
  _progress('b7', 0, 'Pell ordered a sandwich', 3),
  _progress('b2', 1, 'She told him. It took', 6),
  _progress('b3', 1, 'He took it down to breakfast', 12, finished: true),
];

final List<Json> bookmarkSeed = [
  {
    'id': 'm1',
    'bookId': 'b0',
    'chapter': 0,
    'offset': _at('b0', 0, 'On the first cold day'),
    'createdAt': _day(2).toIso8601String(),
  },
  {
    'id': 'm2',
    'bookId': 'b7',
    'chapter': 0,
    'offset': _at('b7', 0, 'The village was nine'),
    'createdAt': _day(3).toIso8601String(),
  },
];

Json _highlight(
  String id,
  String book,
  int chapter,
  String quote,
  String color,
  int daysAgo, [
  String note = '',
]) => {
  'id': id,
  'bookId': book,
  'chapter': chapter,
  'start': _at(book, chapter, quote),
  'end': _at(book, chapter, quote) + quote.length,
  'color': color,
  'note': note,
  'createdAt': _day(daysAgo).toIso8601String(),
};

final List<Json> highlightSeed = [
  _highlight(
    'h1',
    'b0',
    0,
    'Instead it lay perfectly flat against the stones, as if it were listening.',
    'amber',
    2,
  ),
  _highlight(
    'h2',
    'b0',
    1,
    'Keep it, as you would keep a promise or a dog."',
    'green',
    1,
    'The whole book in one line?',
  ),
  _highlight(
    'h3',
    'b2',
    0,
    'Most mending, her grandmother said, is just holding two things together and leaving them alone.',
    'amber',
    7,
    'Read this at the wedding.',
  ),
  _highlight(
    'h4',
    'b3',
    0,
    'Then, because it was only sensible, he picked up a pen and drew a very small house in the very middle of the blank.',
    'blue',
    13,
  ),
  _highlight(
    'h5',
    'b7',
    0,
    'In twenty minutes not one of them had dealt.',
    'green',
    3,
  ),
];

final List<Json> shelfSeed = [
  {
    'id': 's1',
    'name': 'Read by the sea',
    'bookIds': ['b0', 'b7'],
  },
  {
    'id': 's2',
    'name': 'Gentle magic',
    'bookIds': ['b1', 'b3', 'b0'],
  },
  {
    'id': 's3',
    'name': 'Book club, spring',
    'bookIds': ['b4'],
  },
];

Json _word(
  String word,
  String meaning,
  String book,
  String sentence,
  int box,
  int dueIn,
) => {
  'id': word,
  'meaning': meaning,
  'bookId': book,
  'sentence': sentence,
  'box': box,
  'dueOn': _day(-dueIn).dateOnly.toIso8601String(),
  'addedAt': _day(9 - box).toIso8601String(),
};

final List<Json> wordSeed = [
  _word(
    'ledger',
    'A book of accounts or regular records.',
    'b0',
    'A very old woman sat beside the stair with a ledger open across her knees, and she did not look up.',
    1,
    0,
  ),
  _word(
    'bollard',
    'A short, thick post for tying up ships.',
    'b0',
    'A gull regarded her from a bollard with one yellow eye.',
    1,
    0,
  ),
  _word(
    'scions',
    'Young shoots cut for grafting.',
    'b2',
    'She carried a knife, a ball of twine and a bundle of scions wrapped in wet newspaper.',
    2,
    -1,
  ),
  _word(
    'cairn',
    'A pile of stones that marks a path or a place.',
    'b3',
    'And he knew that his father, who had drawn every cairn and contour between two seas, had gone round that thumbprint with the greatest possible care.',
    3,
    3,
  ),
  _word(
    'meridian',
    'A line on a map from pole to pole.',
    'b3',
    'He knew how to rule a meridian so finely that it seemed to hum.',
    5,
    20,
  ),
];

final List<Json> daySeed = [
  for (final (i, minutes) in [
    6,
    24,
    21,
    26,
    27,
    20,
    22,
    32,
    22,
    0,
    25,
    14,
    19,
    30,
    0,
    22,
    23,
    21,
    12,
    28, //
    35, 0, 16, 9, 24, 20, 0, 31, 11, 22, 26, 0, 0, 18, 24, 21, 25, 0, 13, 20, //
    29, 22, 24, 26, 21, 20, 23, 28, 22, 0, 0, 17, 12, 0, 21, 25, 0, 15, 8, 0, //
    22, 14, 0, 0, 19, 26, 10, 0, 24, 0, 12, 16, 0, 20, 9, 0, 0, 14, 11,
  ].indexed)
    if (minutes > 0)
      {
        'id': Fmt.pattern('yyyy-MM-dd', _day(i)),
        'date': _day(i).dateOnly.toIso8601String(),
        'seconds': minutes * 60,
        'words': minutes * (205 + i % 5 * 9),
      },
];
