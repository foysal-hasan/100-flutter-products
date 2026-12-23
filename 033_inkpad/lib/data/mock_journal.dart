import 'package:inkpad/core/core.dart';

const _entries = <(int daysAgo, String text)>[
  (
    1,
    'Finished the outline over coffee. It finally has a shape: one story, one number, three habits.',
  ),
  (2, 'Rain all day. Tried the roasted tomato soup and it was worth the wait.'),
  (
    3,
    'Long walk along the canal with Ines. We talked about moving closer to the sea, again.',
  ),
  (
    4,
    'The release went out at noon. Quiet afternoon, nobody noticed, which is the best compliment.',
  ),
  (6, 'Ran twelve kilometres without stopping. Legs of lead, head very clear.'),
  (
    7,
    'Called my brother. He is learning to bake and already better at it than me.',
  ),
  (8, 'Sorted the bookshelf by colour. Regretted it. Sorted it by author.'),
  (11, 'A slow Sunday. Bread, paper, a nap.'),
  (12, 'Good feedback on the first slides: fewer words, more pictures.'),
  (13, 'Booked Lisbon. Five days, one small bag.'),
  (16, 'Lost an hour looking for the keys. They were in the fridge.'),
  (18, 'Met the new neighbours. They own a very loud, very kind dog.'),
  (19, 'Read half of How Rivers Think in one sitting.'),
  (23, 'First frost. The balcony plants are inside now.'),
  (27, 'Started this journal. Keep it short, keep it honest.'),
];

final List<Json> mockJournal = [
  for (final (days, text) in _entries) _entry(days, text),
];

Json _entry(int daysAgo, String text) {
  final now = DateTime.now();
  final day = DateTime(now.year, now.month, now.day - daysAgo);
  final written = DateTime(day.year, day.month, day.day, 21, 40);
  return {
    'id': 'j$daysAgo',
    'title': '',
    'body': text,
    'color': 'paper',
    'labels': const <String>[],
    'status': 'active',
    'journalDay': day.toIso8601String(),
    'createdAt': written.toIso8601String(),
    'updatedAt': written.toIso8601String(),
  };
}
