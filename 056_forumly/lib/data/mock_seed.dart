import 'package:forumly/core/core.dart';

import 'seed_replies.dart';
import 'seed_threads.dart';

/// Id the mock backend gives the demo account.
const demoUser = 'demo';

String hoursAgo(num hours) => DateTime.now()
    .subtract(Duration(minutes: (hours * 60).round()))
    .toIso8601String();

Json _community(
  String id,
  String name,
  String about,
  String icon,
  int color,
  int others,
  List<String> moderators,
  List<String> rules, {
  bool joined = false,
  int days = 900,
}) => {
  'id': id,
  'name': name,
  'about': about,
  'icon': icon,
  'color': color,
  'otherMembers': others,
  'moderatorIds': moderators,
  'rules': rules,
  'joined': joined,
  'createdAt': hoursAgo(24 * days),
};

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

Json _report(
  String id,
  String target,
  String targetId,
  String? community,
  String reporter,
  String reason,
  num hours, {
  String note = '',
  String status = 'open',
  num? resolvedHours,
}) => {
  'id': id,
  'target': target,
  'targetId': targetId,
  'communityId': community,
  'reporterId': reporter,
  'reason': reason,
  'note': note,
  'status': status,
  'createdAt': hoursAgo(hours),
  'resolvedAt': resolvedHours == null ? null : hoursAgo(resolvedHours),
};

final MockSeed mockSeed = {
  'communities': [
    _community(
      'design',
      'Design',
      'Interfaces, type and the craft of making things clear.',
      'palette',
      0xFFDB2777,
      48210,
      ['mina', 'theo'],
      [
        'Critique the work, not the person',
        'Say what feedback you want when you share work',
        'No job adverts',
      ],
      joined: true,
    ),
    _community(
      'coding',
      'Coding',
      'Practical talk about building and running software.',
      'code',
      0xFF2563EB,
      91740,
      ['sara'],
      [
        'Post code as text, not screenshots',
        'Search before asking',
        'Be kind to beginners',
      ],
      joined: true,
    ),
    _community(
      'balcony',
      'Balcony Growers',
      'Herbs, tomatoes and too many pots in too little space.',
      'garden',
      0xFF0F8A6B,
      1284,
      [demoUser, 'hana'],
      [
        'Name the plant and your climate when asking for help',
        'No selling or affiliate links',
        'Photos of failures are welcome',
      ],
      joined: true,
      days: 210,
    ),
    _community(
      'cooking',
      'Cooking',
      'Home cooks fixing dinner together.',
      'cooking',
      0xFFC2410C,
      67330,
      ['priya'],
      ['Include quantities in recipes', 'No food shaming'],
      joined: true,
    ),
    _community(
      'gaming',
      'Gaming',
      'Every platform, no gatekeeping.',
      'games',
      0xFF7C3AED,
      120450,
      ['omar'],
      ['Mark spoilers in the title', 'No console wars'],
    ),
    _community(
      'science',
      'Science',
      'Curious questions with sources.',
      'science',
      0xFFB45309,
      73900,
      ['jonas'],
      ['Link a source for claims', 'No medical advice'],
      joined: true,
    ),
    _community(
      'music',
      'Music',
      'What you play, and what is playing.',
      'music',
      0xFFDC2626,
      55120,
      ['lena'],
      ['No low-effort top ten lists', 'Tag self-promotion as Show and tell'],
    ),
    _community(
      'bikes',
      'Bike Commuters',
      'Getting to work on two wheels, in any weather.',
      'bike',
      0xFF0E7490,
      9870,
      ['kofi'],
      ['Helmet debates go in the weekly thread'],
      days: 420,
    ),
  ],
  'members': [
    _member(
      'mina',
      'Mina Okafor',
      'minaok',
      'Product designer. Collects old transit maps.',
      820,
    ),
    _member(
      'theo',
      'Theo Lindqvist',
      'theol',
      'Backend engineer, reluctant manager.',
      760,
    ),
    _member(
      'priya',
      'Priya Nair',
      'priyacooks',
      'I test recipes three times so you can do it once.',
      640,
    ),
    _member(
      'jonas',
      'Jonas Weber',
      'jweber',
      'Physics teacher. Late piano student.',
      590,
    ),
    _member('lena', 'Lena Duarte', 'lenad', 'Sound engineer in Porto.', 505),
    _member(
      'sara',
      'Sara Haddad',
      'sarah',
      'Writes compilers for fun and tests for sleep.',
      870,
    ),
    _member('omar', 'Omar Castillo', 'omarc', 'Couch co-op champion.', 410),
    _member(
      'hana',
      'Hana Suzuki',
      'hanas',
      'Telescope on the roof, basil on the sill.',
      330,
    ),
    _member(
      'kofi',
      'Kofi Mensah',
      'kofirides',
      '14 km each way. Yes, in rain.',
      390,
    ),
    _member('ines', 'Ines Moreau', 'inesm', 'New here. Mostly reading.', 24),
    _member('dex', 'Dex Marlow', 'dexm', 'Just asking questions.', 60),
    _member('scout', 'Deal Scout', 'dealscout', 'Best garden deals daily!', 3),
  ],
  'bonds': [
    _bond('mina', 'follow', 60),
    _bond('hana', 'follow', 45),
    _bond('omar', 'mute', 12),
    _bond('dex', 'block', 9),
  ],
  'reports': [
    _report('rp1', 'thread', 't25', 'balcony', 'hana', 'spam', 5),
    _report(
      'rp2',
      'thread',
      't25',
      'balcony',
      'ines',
      'spam',
      4,
      note: 'Same link in three communities.',
    ),
    _report('rp3', 'thread', 't25', 'balcony', 'priya', 'spam', 3),
    _report(
      'rp4',
      'reply',
      'r34',
      'balcony',
      'kofi',
      'harassment',
      9,
      note: 'No need to talk to beginners like this.',
    ),
    _report(
      'rp5',
      'reply',
      'r99',
      'coding',
      demoUser,
      'spam',
      50,
      status: 'upheld',
      resolvedHours: 30,
    ),
  ],
  'drafts': [
    {
      'id': 'd1',
      'title': 'A watering schedule that survived my holiday',
      'body':
          'Two weeks away, eleven pots, no neighbour with a key. Here is what I rigged up with string and a bucket.',
      'communityId': 'balcony',
      'flair': 'guide',
      'updatedAt': hoursAgo(30),
    },
    {
      'id': 'd2',
      'title': 'Naming design tokens',
      'body': '',
      'communityId': 'design',
      'flair': 'question',
      'updatedAt': hoursAgo(98),
    },
  ],
  'threads': seedThreads,
  'replies': seedReplies,
};
