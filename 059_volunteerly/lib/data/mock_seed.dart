import 'package:volunteerly/core/core.dart';

import 'seed_history.dart';
import 'seed_opportunities.dart';
import 'seed_updates.dart';

/// Id the mock backend gives the demo account.
const demoUser = 'demo';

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

Json _organisation(
  String id,
  String name,
  String cause,
  String place,
  String coordinator,
  int since,
  int followers,
  String about, {
  bool followed = false,
  bool verified = true,
}) => {
  'id': id,
  'name': name,
  'cause': cause,
  'place': place,
  'coordinator': coordinator,
  'since': since,
  'followers': followers,
  'about': about,
  'followed': followed,
  'verified': verified,
};

Json _member(String id, String name, String handle, String bio, int days) => {
  'id': id,
  'name': name,
  'handle': handle,
  'bio': bio,
  'joinedAt': dayAt(-days, 12),
};

Json _crew(
  String id,
  String name,
  String motto,
  List<String> members,
  int goal, {
  bool joined = false,
}) => {
  'id': id,
  'name': name,
  'motto': motto,
  'memberIds': members,
  'monthlyGoal': goal,
  'joined': joined,
};

Json _bond(String member, String kind, int days) => {
  'id': '${kind}_$member',
  'memberId': member,
  'kind': kind,
  'since': dayAt(-days, 12),
};

final MockSeed mockSeed = {
  'organisations': [
    _organisation(
      'g1',
      'Alder Valley Trust',
      'nature',
      'Mill Bridge',
      'Freya Lund',
      1998,
      1840,
      'Looks after eleven kilometres of river, two meadows and one very loud heron colony.',
      followed: true,
    ),
    _organisation(
      'g2',
      'Long Table Kitchen',
      'food',
      'St Clare Hall',
      'Marcus Bell',
      2011,
      960,
      'Serves a three-course supper every week. Guests, volunteers and neighbours eat together.',
      followed: true,
    ),
    _organisation(
      'g3',
      'Bright Desk',
      'learning',
      'North Library',
      'Anita Rao',
      2014,
      720,
      'Free homework clubs and reading hours in four libraries.',
    ),
    _organisation(
      'g4',
      'Second Paw Shelter',
      'animals',
      'Harrow Lane',
      'Joel Brandt',
      2006,
      2310,
      'Finds homes for around three hundred dogs and cats a year.',
    ),
    _organisation(
      'g5',
      'Goldenhour House',
      'elders',
      'Goldenhour House',
      'Miriam Stone',
      1987,
      410,
      'A care home with an open door policy and a serious card league.',
    ),
    _organisation(
      'g6',
      'Clear Tide',
      'nature',
      'Pebble Beach',
      'Nico Ferreira',
      2017,
      1530,
      'Beach clean-ups with proper science: every item is counted and published.',
    ),
    _organisation(
      'g7',
      'Pantry Share',
      'food',
      'Unit 4, Dock Road',
      'Dana Whitlock',
      2020,
      540,
      'Packs weekend boxes for families who would otherwise go without.',
      verified: false,
    ),
  ],
  'opportunities': seedOpportunities,
  'commitments': seedCommitments,
  'members': [
    _member(
      'leo',
      'Leo Hart',
      'leoh',
      'Weekday teacher, weekend tree planter.',
      620,
    ),
    _member(
      'sofia',
      'Sofia Marin',
      'sofiam',
      'Runs the dish station like a ship.',
      540,
    ),
    _member('amir', 'Amir Nasser', 'amirn', 'Will carry the heavy boxes.', 410),
    _member(
      'june',
      'June Abbott',
      'juneab',
      'Retired nurse. First aid kit always packed.',
      380,
    ),
    _member('tess', 'Tess Lindgren', 'tessl', 'Here for the dogs.', 260),
    _member(
      'yusuf',
      'Yusuf Demir',
      'yusufd',
      'Maths, chess and terrible puns.',
      190,
    ),
    _member(
      'clara',
      'Clara Voigt',
      'clarav',
      'New in town, trying everything once.',
      60,
    ),
    _member(
      'rick',
      'Rick Dalton',
      'rickd',
      'Growth consultant. Ask me how.',
      12,
    ),
    _member('dex', 'Dex Calder', 'dexc', 'Selling raffle tickets.', 90),
    _member('ivy', 'Ivy Marsh', 'ivym', 'Shares every step of the day.', 160),
  ],
  'crews': [
    _crew(
      'w1',
      'Riverside Crew',
      'Muddy boots, clean river',
      ['leo', 'sofia', 'amir', 'june', 'rick'],
      40,
      joined: true,
    ),
    _crew('w2', 'Tail Waggers', 'All walks, no leash drama', [
      'tess',
      'clara',
    ], 20),
    _crew('w3', 'Page Turners', 'One more chapter', [
      'yusuf',
      'leo',
      'clara',
    ], 25),
  ],
  'updates': seedUpdates,
  'signups': seedSignups,
  'profile': [
    {
      'id': 'me',
      'skills': ['outdoors', 'listening', 'tech'],
      'causes': ['nature', 'food'],
      'slots': [
        {'weekday': 4, 'part': 'evening'},
        {'weekday': 6, 'part': 'morning'},
        {'weekday': 6, 'part': 'afternoon'},
        {'weekday': 7, 'part': 'morning'},
      ],
      'maxDistanceKm': 10,
    },
  ],
  'bonds': [_bond('dex', 'block', 40), _bond('ivy', 'mute', 12)],
  'reports': <Json>[],
};
