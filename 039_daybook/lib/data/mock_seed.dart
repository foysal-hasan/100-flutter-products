import 'package:daybook/core/core.dart';

import 'seed_entries.dart';

DateTime _day(int daysAgo, [int years = 0]) {
  final now = DateTime.now();
  return DateTime(now.year - years, now.month, now.day - daysAgo, 21, 10);
}

final MockSeed mockSeed = {
  'journals': const [
    {'id': 'daily', 'name': 'Daily pages', 'color': 0xFF92400E},
    {'id': 'travel', 'name': 'Travel', 'color': 0xFF0F766E},
    {'id': 'music', 'name': 'Choir and music', 'color': 0xFF7C3AED},
  ],
  'entries': [
    for (final (i, e) in seedEntries.indexed)
      {
        'id': 'd$i',
        'date': _day(e.daysAgo, e.yearsAgo).toIso8601String(),
        'title': e.title,
        'body': e.body,
        'prompt': e.prompt,
        'journalId': e.journal,
        'mood': e.mood.name,
        'tags': e.tags,
        'place': e.place,
        'favourite': e.favourite,
      },
  ],
  'letters': [
    {
      'id': 'l1',
      'title': 'To me, after the first winter here',
      'body':
          'By now you know which floorboard creaks.\n\nI hope you kept the '
          'radiator’s name and that the neighbours still wave. If the flat '
          'feels small, remember how big it was with no furniture.\n\n'
          '**One request:** ring Grandad today.',
      'writtenAt': _day(180).toIso8601String(),
      'opensOn': _day(1).toIso8601String(),
    },
    {
      'id': 'l2',
      'title': 'Before the spring concert',
      'body': 'Breathe low. Look at Anya for the entry. You know this piece.',
      'writtenAt': _day(24).toIso8601String(),
      'opensOn': _day(-86).toIso8601String(),
    },
    {
      'id': 'l3',
      'title': 'Next birthday',
      'body': 'Did you learn to rest? Be honest.',
      'writtenAt': _day(60).toIso8601String(),
      'opensOn': _day(-240).toIso8601String(),
    },
    {
      'id': 'l4',
      'title': 'When the course ends',
      'body': 'You were afraid of the first evening. Look at you now.',
      'writtenAt': _day(200).toIso8601String(),
      'opensOn': _day(48).toIso8601String(),
      'openedAt': _day(47).toIso8601String(),
    },
  ],
  'prompts': const [
    {'id': 'p1', 'text': 'What did I hear in rehearsal that nobody else did?'},
    {'id': 'p2', 'text': 'Which plant needs me today?'},
  ],
};
