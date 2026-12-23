import 'package:bookclub/core/core.dart';

import 'mock_seed.dart';

Json _entry(
  String book,
  String status,
  int addedDays, {
  int page = 0,
  int rating = 0,
  String review = '',
  int? finishedDays,
}) => {
  'id': book,
  'bookId': book,
  'status': status,
  'addedAt': dayAt(-addedDays, 9),
  'page': page,
  'rating': rating,
  'review': review,
  'finishedAt': finishedDays == null ? null : dayAt(-finishedDays, 22),
};

final List<Json> seedShelf = [
  _entry('b1', 'reading', 26, page: 236),
  _entry('b2', 'reading', 14, page: 96),
  _entry('b3', 'finished', 45, page: 376, finishedDays: 4),
  _entry('b8', 'reading', 20, page: 71),
  _entry(
    'b7',
    'finished',
    80,
    page: 198,
    rating: 5,
    finishedDays: 41,
    review:
        'The sixth door will stay with me. Read one a night, not all at once.',
  ),
  _entry(
    'b9',
    'finished',
    140,
    page: 352,
    rating: 4,
    finishedDays: 88,
    review: 'Slow in the middle, devastating at the end.',
  ),
  _entry('b10', 'finished', 180, page: 304, rating: 3, finishedDays: 130),
  _entry(
    'b11',
    'finished',
    220,
    page: 276,
    rating: 5,
    finishedDays: 176,
    review: 'I called my father halfway through.',
  ),
  _entry('b14', 'finished', 260, page: 268, rating: 4, finishedDays: 215),
  _entry('b13', 'want', 12),
  _entry('b16', 'want', 6),
  _entry('b5', 'want', 33),
  _entry('b6', 'dropped', 150, page: 140),
];

Json _session(
  String id,
  String book,
  int days,
  int hour,
  int from,
  int to,
  int minutes,
) => {
  'id': id,
  'bookId': book,
  'fromPage': from,
  'toPage': to,
  'minutes': minutes,
  'at': dayAt(-days, hour),
};

final List<Json> seedSessions = [
  _session('s1', 'b1', 1, 21, 214, 236, 38),
  _session('s2', 'b2', 1, 8, 80, 96, 24),
  _session('s3', 'b1', 2, 22, 190, 214, 41),
  _session('s4', 'b8', 3, 7, 52, 71, 40),
  _session('s5', 'b3', 4, 20, 318, 376, 88),
  _session('s6', 'b3', 5, 21, 262, 318, 84),
  _session('s7', 'b2', 6, 23, 51, 80, 44),
  _session('s8', 'b1', 8, 21, 151, 190, 66),
  _session('s9', 'b3', 9, 20, 201, 262, 95),
  _session('s10', 'b1', 11, 21, 112, 151, 64),
  _session('s11', 'b8', 12, 8, 20, 52, 61),
  _session('s12', 'b2', 13, 22, 0, 51, 78),
  _session('s13', 'b1', 16, 21, 60, 112, 90),
  _session('s14', 'b3', 18, 21, 120, 201, 121),
  _session('s15', 'b8', 19, 9, 0, 20, 36),
  _session('s16', 'b1', 23, 20, 0, 60, 100),
  _session('s17', 'b3', 27, 20, 0, 120, 190),
];

final List<Json> seedNotes = [
  {
    'id': 'n1',
    'bookId': 'b1',
    'text': 'You do not inherit land. You inherit the arguments about it.',
    'page': 58,
    'isQuote': true,
    'createdAt': dayAt(-16, 21),
  },
  {
    'id': 'n2',
    'bookId': 'b1',
    'text':
        'Watch the well. It is mentioned in every chapter about the mother.',
    'page': 149,
    'isQuote': false,
    'createdAt': dayAt(-11, 22),
  },
  {
    'id': 'n3',
    'bookId': 'b7',
    'text': 'The door was not locked. It was only polite.',
    'page': 104,
    'isQuote': true,
    'createdAt': dayAt(-44, 23),
  },
  {
    'id': 'n4',
    'bookId': 'b3',
    'text': 'Silence is a system. Somebody is on shift.',
    'page': 212,
    'isQuote': true,
    'createdAt': dayAt(-9, 20),
  },
  {
    'id': 'n5',
    'bookId': 'b8',
    'text': 'Bring this one on the Sunday walk and check the stream bank.',
    'page': 44,
    'isQuote': false,
    'createdAt': dayAt(-12, 8),
  },
];
