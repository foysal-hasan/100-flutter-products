import 'package:cinelog/core/core.dart';

String _daysAgo(int days, [int hour = 20]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - days, hour).toIso8601String();
}

Json _viewing(
  int film,
  int daysAgo,
  double stars, {
  String review = '',
  String venue = 'home',
  String companions = '',
  String tags = '',
  bool spoilers = false,
}) => {
  'id': 'v${film}_$daysAgo',
  'filmId': 'f$film',
  'on': _daysAgo(daysAgo),
  'stars': stars,
  'review': review,
  'venue': venue,
  'companions': companions,
  'hasSpoilers': spoilers,
  'tags': tags.isEmpty ? const <String>[] : tags.split(','),
};

final List<Json> viewingSeed = [
  _viewing(
    1,
    2,
    5,
    review:
        'That final shot across the flats. I sat through the credits and then some.',
    venue: 'cinema',
    companions: 'Mina',
    tags: 'slow burn,crying',
  ),
  _viewing(
    2,
    6,
    4,
    review: 'Slow, strange and generous. The tomatoes deserve an award.',
  ),
  _viewing(
    23,
    6,
    3.5,
    review: 'Exactly what a tired Friday needed.',
    tags: 'cosy',
  ),
  _viewing(
    3,
    13,
    3,
    review: 'Great first hour, loses its nerve later.',
    companions: 'Mina, Joel',
  ),
  _viewing(
    4,
    19,
    4,
    review: 'My palms were sweating. The lift scene!',
    venue: 'cinema',
  ),
  _viewing(
    5,
    34,
    4.5,
    review: 'I called my grandmother afterwards.',
    tags: 'crying',
  ),
  _viewing(
    6,
    47,
    5,
    review: 'Every frame could be a print on my wall.',
    venue: 'cinema',
    companions: 'Joel',
    tags: 'comfort',
  ),
  _viewing(22, 58, 3, venue: 'travelling'),
  _viewing(
    17,
    71,
    5,
    review: 'The whale speaks once and I was gone.',
    tags: 'comfort,crying',
  ),
  _viewing(
    24,
    85,
    3.5,
    review: 'Beautifully shot, a little pleased with itself.',
  ),
  _viewing(
    13,
    102,
    4.5,
    review: 'He runs the burnt reel, and it is just the town waving.',
    spoilers: true,
    tags: 'about cinema',
  ),
  _viewing(
    21,
    118,
    2.5,
    review: 'Charming leads, no gravity in any sense.',
    venue: 'cinema',
  ),
  _viewing(6, 131, 5, companions: 'Mina', tags: 'comfort'),
  _viewing(11, 149, 4, review: 'Eighty-eight minutes and not one wasted.'),
  _viewing(
    20,
    163,
    4.5,
    review: 'Watched it with the lights off, as instructed.',
    tags: 'comfort',
  ),
  _viewing(18, 188, 3.5),
  _viewing(
    12,
    206,
    4,
    review: 'Karga films water better than anyone.',
    venue: 'cinema',
    tags: 'slow burn',
  ),
  _viewing(19, 221, 4, companions: 'Joel', tags: 'slow burn'),
  _viewing(15, 240, 2, review: 'Two shoes, one joke.', venue: 'travelling'),
  _viewing(17, 268, 4.5, venue: 'cinema', companions: 'Mina'),
  _viewing(6, 402, 4.5, venue: 'cinema'),
  _viewing(
    1,
    418,
    4.5,
    review: 'First time. I will need another.',
    venue: 'cinema',
  ),
  _viewing(13, 455, 4),
];

final List<Json> listSeed = [
  {
    'id': 'l1',
    'name': 'Films that made me call home',
    'description': 'Tissues recommended. Phone charged.',
    'isRanked': true,
    'filmIds': ['f17', 'f5', 'f1', 'f13', 'f30'],
  },
  {
    'id': 'l2',
    'name': 'Everything by Haru Minase',
    'description': 'In the order he made them.',
    'isRanked': false,
    'filmIds': ['f20', 'f17', 'f11', 'f6', 'f28'],
  },
  {
    'id': 'l3',
    'name': 'Under 100 minutes',
    'description': 'For school nights.',
    'isRanked': false,
    'filmIds': ['f10', 'f3', 'f11', 'f23', 'f15', 'f18'],
  },
];

Json _member(String id, String name, String bio, [bool followed = true]) => {
  'id': id,
  'name': name,
  'bio': bio,
  'isFollowed': followed,
};

final List<Json> memberSeed = [
  _member('m1', 'Mina Sorrel', 'Cries at trailers. Row G, always.'),
  _member('m2', 'Joel Arkwright', 'Projectionist by night, plumber by day.'),
  _member('m3', 'Tove Lindgren', 'Three stars is a good review.'),
  _member('m4', 'Rafi Okonjo', 'Here for the scores and the stunts.', false),
  _member(
    'm5',
    'Celeste Wu',
    'Animation is cinema. Ask me about storyboards.',
    false,
  ),
];

Json _review(
  String member,
  int film,
  int hoursAgo,
  double stars, [
  String text = '',
  int likes = 0,
  bool spoilers = false,
]) => {
  'id': '${member}_$film',
  'memberId': member,
  'filmId': 'f$film',
  'stars': stars,
  'at': DateTime.now().subtract(Duration(hours: hoursAgo)).toIso8601String(),
  'text': text,
  'likes': likes,
  'likedByMe': false,
  'hasSpoilers': spoilers,
};

final List<Json> reviewSeed = [
  _review(
    'm1',
    30,
    5,
    4.5,
    'Two people mending a wall for a hundred minutes. I have never been so gripped by mortar.',
    38,
  ),
  _review(
    'm2',
    7,
    20,
    4,
    'The sound design alone is worth the ticket. Sit in the middle.',
    21,
  ),
  _review('m3', 1, 49, 4, 'Restrained, patient, salty.', 12),
  _review(
    'm1',
    1,
    60,
    5,
    'Went with a friend. We did not speak on the bus home.',
    45,
  ),
  _review('m4', 4, 80, 4.5, 'They really hung the camera out there!', 9),
  _review(
    'm2',
    9,
    120,
    3.5,
    'He was never the understudy. Watch the first scene again.',
    14,
    true,
  ),
  _review(
    'm5',
    6,
    150,
    5,
    'The string is drawn by hand in every single frame.',
    67,
  ),
  _review('m3', 10, 200, 3, 'Three stars is a good review.', 8),
  _review('m1', 17, 700, 5, 'The whale.', 52),
  _review('m1', 3, 900, 3.5),
  _review('m1', 6, 1200, 4.5),
  _review(
    'm2',
    13,
    1300,
    5,
    'They got the splice right. Nobody ever gets the splice right.',
    71,
  ),
  _review('m2', 4, 1400, 3.5),
  _review('m2', 12, 1600, 4),
  _review('m2', 15, 1700, 3),
  _review('m3', 5, 1500, 3, 'Sweet. A letter too long.', 6),
  _review('m3', 6, 1800, 3.5),
  _review('m3', 21, 1900, 1.5, 'No.', 33),
  _review('m4', 22, 1000, 4),
  _review('m4', 21, 1100, 4),
  _review('m4', 15, 1250, 4, 'The car chase in slippers. Perfect.', 11),
  _review('m5', 11, 800, 5, 'Moss blinks once. It took them six weeks.', 40),
  _review('m5', 20, 1350, 4.5),
  _review('m5', 17, 1450, 5),
];
