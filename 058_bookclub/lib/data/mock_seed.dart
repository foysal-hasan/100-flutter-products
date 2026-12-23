import 'package:bookclub/core/core.dart';

import 'seed_books.dart';
import 'seed_clubs.dart';
import 'seed_meetings.dart';
import 'seed_shelf.dart';
import 'seed_talk.dart';

/// Id the mock backend gives the demo account.
const demoUser = 'demo';

String hoursAgo(num hours) => DateTime.now()
    .subtract(Duration(minutes: (hours * 60).round()))
    .toIso8601String();

/// [hour] o'clock, [days] from today; negative days are in the past.
String dayAt(int days, int hour, [int minute = 0]) {
  final now = DateTime.now();
  return DateTime(
    now.year,
    now.month,
    now.day + days,
    hour,
    minute,
  ).toIso8601String();
}

Json _member(String id, String name, String handle, String bio, int days) => {
  'id': id,
  'name': name,
  'handle': handle,
  'bio': bio,
  'joinedAt': hoursAgo(24 * days),
};

Json _bond(String member, String kind, int days) => {
  'id': '${kind}_$member',
  'memberId': member,
  'kind': kind,
  'since': hoursAgo(24 * days),
};

final MockSeed mockSeed = {
  'books': seedBooks,
  'shelf': seedShelf,
  'sessions': seedSessions,
  'notes': seedNotes,
  'clubs': seedClubs,
  'meetings': seedMeetings,
  'nominations': seedNominations,
  'posts': seedPosts,
  'members': [
    _member(
      'hugo',
      'Hugo Lind',
      'hugol',
      'Reads the last page first. Sorry.',
      700,
    ),
    _member(
      'rosa',
      'Rosa Tan',
      'rosatan',
      'Translator. Slow reader, happy reader.',
      610,
    ),
    _member(
      'milo',
      'Milo Grant',
      'milog',
      'Finished it on the train again.',
      540,
    ),
    _member(
      'petra',
      'Petra Novak',
      'petran',
      'Suspects everyone by chapter two.',
      480,
    ),
    _member(
      'asha',
      'Asha Rao',
      'asharao',
      'Astronomer with a weakness for epilogues.',
      420,
    ),
    _member(
      'tobias',
      'Tobias Wren',
      'tobiasw',
      'Second-hand shops and first editions.',
      300,
    ),
    _member(
      'nadia',
      'Nadia Klein',
      'nadiak',
      'Three books at once, always.',
      210,
    ),
    _member('gus', 'Gus Farrow', 'gusf', 'Here to discuss. Loudly.', 45),
    _member('dex', 'Dex Calder', 'dexc', 'Posts endings in the title.', 90),
    _member('ivy', 'Ivy Marsh', 'ivym', 'Live-blogs every chapter.', 160),
  ],
  'bonds': [
    _bond('rosa', 'follow', 120),
    _bond('petra', 'follow', 60),
    _bond('dex', 'block', 40),
    _bond('ivy', 'mute', 12),
  ],
  'reports': <Json>[],
};
