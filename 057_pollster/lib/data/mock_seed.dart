import 'package:pollster/core/core.dart';

import 'seed_comments.dart';
import 'seed_polls.dart';

/// Id the mock backend gives the demo account.
const demoUser = 'demo';

/// Timestamp [hours] from now; negative values are in the past.
String hoursFromNow(num hours) => DateTime.now()
    .add(Duration(minutes: (hours * 60).round()))
    .toIso8601String();

Json _member(String id, String name, String handle, String bio, int days) => {
  'id': id,
  'name': name,
  'handle': handle,
  'bio': bio,
  'joinedAt': hoursFromNow(-24 * days),
};

Json _bond(String member, String kind, int days) => {
  'id': '${kind}_$member',
  'memberId': member,
  'kind': kind,
  'since': hoursFromNow(-24 * days),
};

final MockSeed mockSeed = {
  'polls': seedPolls,
  'comments': seedComments,
  'members': [
    _member(
      'ivo',
      'Ivo Marsh',
      'ivomarsh',
      'Asks the questions your group chat avoids.',
      410,
    ),
    _member(
      'dara',
      'Dara Finch',
      'darafinch',
      'UX researcher. Yes, this is also work.',
      365,
    ),
    _member(
      'celia',
      'Celia Brandt',
      'celiab',
      'Film club organiser in Leipzig.',
      290,
    ),
    _member('tomas', 'Tomas Vega', 'tvega', 'Has opinions about luggage.', 240),
    _member(
      'amara',
      'Amara Bello',
      'amarab',
      'Runs before breakfast, argues after.',
      180,
    ),
    _member('kenji', 'Kenji Mori', 'kenjim', 'Keyboard collector.', 150),
    _member(
      'lotte',
      'Lotte Visser',
      'lottev',
      'Bakes on Sundays, regrets nothing.',
      95,
    ),
    _member(
      'rafi',
      'Rafi Cohen',
      'rafic',
      'Statistician. Mind the sample size.',
      520,
    ),
    _member('buzz', 'Buzz Harlan', 'buzzh', 'Hot takes only.', 20),
  ],
  'bonds': [
    _bond('dara', 'follow', 40),
    _bond('rafi', 'follow', 90),
    _bond('buzz', 'mute', 5),
  ],
  'reports': <Json>[],
};
