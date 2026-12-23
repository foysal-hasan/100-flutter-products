import 'package:newswire/core/core.dart';

import 'article_record.dart';

Json _follow(String kind, String key) => {
  'id': '${kind}_$key',
  'kind': kind,
  'key': key,
};

final List<Json> followSeed = [
  _follow('section', 'science'),
  _follow('section', 'world'),
  _follow('reporter', 'Mara Ellison'),
  _follow('reporter', 'Aiko Lindqvist'),
  _follow('topic', 'Oceans'),
  _follow('topic', 'Cities'),
  _follow('muted', 'Football'),
];

Json _reading(String article, int daysAgo, double progress) {
  final now = DateTime.now();
  final at = daysAgo == 0
      ? now
      : DateTime(
          now.year,
          now.month,
          now.day - daysAgo,
          7 + article.codeUnits.last * 5 % 15,
          article.codeUnits.last * 17 % 60,
        );
  return {
    'id': '${article}_${at.year}-${at.month}-${at.day}',
    'articleId': article,
    'at': at.toIso8601String(),
    'progress': progress,
  };
}

final List<Json> readingSeed = [
  _reading('a7', 0, 1),
  _reading('a4', 0, .55),
  _reading('a8', 1, 1),
  _reading('a3', 1, .4),
  _reading('a9', 1, 1),
  _reading('a10', 1, 1),
  _reading('a11', 2, 1),
  _reading('a14', 3, 1),
  _reading('a17', 3, 1),
  _reading('a16', 4, 1),
  _reading('a18', 5, 1),
  _reading('a20', 5, 1),
  _reading('a22', 7, 1),
  _reading('a21', 9, 1),
];

final List<Json> readingListSeed = [
  {
    'id': 'l1',
    'name': 'Weekend reads',
    'articleIds': ['a5', 'a4', 'a21', 'a11'],
    'createdAt': seedTime(days: 20),
  },
  {
    'id': 'l2',
    'name': 'Sea and shore',
    'articleIds': ['a2', 'a15', 'a7'],
    'createdAt': seedTime(days: 9),
  },
  {
    'id': 'l3',
    'name': 'Ideas for our street',
    'articleIds': ['a1', 'a19'],
    'createdAt': seedTime(days: 2),
  },
];

Json _highlight(
  int id,
  String article,
  int paragraph,
  String color,
  int daysAgo, [
  String note = '',
]) => {
  'id': 'h$id',
  'articleId': article,
  'paragraph': paragraph,
  'color': color,
  'note': note,
  'createdAt': seedTime(days: daysAgo),
};

final List<Json> highlightSeed = [
  _highlight(1, 'a4', 3, 'amber', 0, 'Send this to the parish council.'),
  _highlight(2, 'a3', 2, 'green', 1),
  _highlight(3, 'a9', 2, 'blue', 1, 'Try cancelling the Monday stand-up.'),
  _highlight(4, 'a18', 2, 'green', 5),
  _highlight(5, 'a22', 1, 'amber', 7, 'Lovely word for the scrapbook.'),
];

Json _comment(
  int id,
  String article,
  String author,
  int minutesAgo,
  int likes,
  String body, {
  String? parent,
  String? authorId,
  bool liked = false,
}) => {
  'id': 'c$id',
  'articleId': article,
  'authorId': authorId ?? 'reader$id',
  'author': author,
  'at': seedTime(minutes: minutesAgo),
  'likes': likes,
  'likedByMe': liked,
  'body': body,
  'parentId': parent,
};

final List<Json> commentSeed = [
  _comment(
    1,
    'a1',
    'Hanne Dahl',
    48,
    64,
    'I deliver bread there every morning. The nine o\'clock rule is workable, as long as the bollards actually go down when they should.',
    liked: true,
  ),
  _comment(
    2,
    'a1',
    'Alex Morgan',
    36,
    9,
    'Does the permit scheme cover carers who visit several homes a day?',
    authorId: 'demo',
  ),
  _comment(
    3,
    'a1',
    'Piet Rowan',
    22,
    17,
    'It does. The draft lists carers and nurses by name, on page 14.',
    parent: 'c2',
  ),
  _comment(
    4,
    'a1',
    'Marisol Teague',
    15,
    5,
    'My restaurant is on the quay. I voted no, but I will be the first to put tables where the parking was.',
  ),
  _comment(
    5,
    'a4',
    'Bram Oster',
    300,
    41,
    'We used the same radios for our harbour. Buy spare antennas before winter, not after.',
  ),
  _comment(
    6,
    'a4',
    'Wen Halloway',
    240,
    22,
    'The chapter on sheep is worth the whole forty pages.',
  ),
  _comment(
    7,
    'a2',
    'Dina Marsh',
    95,
    30,
    'Provisional names have a habit of sticking. I hope Lantern Shelf does.',
  ),
  _comment(
    8,
    'a5',
    'Theo Lindgren',
    420,
    18,
    'I was in the hall on Thursday. Nobody moved during those forty seconds.',
  ),
  _comment(
    9,
    'a6',
    'Year 9 Geography',
    600,
    112,
    'He is still making us do the homework.',
  ),
  _comment(
    10,
    'a11',
    'Alex Morgan',
    2700,
    3,
    'Our branch should try this with a shelf of travel guides.',
    authorId: 'demo',
  ),
  _comment(
    11,
    'a11',
    'Lotte Brandt',
    2600,
    6,
    'We did! Half of the towns in ours no longer exist.',
    parent: 'c10',
  ),
];

final List<Json> keywordSeed = [
  {'id': 'k1', 'phrase': 'coral', 'isEnabled': true},
  {'id': 'k2', 'phrase': 'night train', 'isEnabled': true},
  {'id': 'k3', 'phrase': 'four-day week', 'isEnabled': false},
];
