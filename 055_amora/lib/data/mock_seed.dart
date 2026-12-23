import 'package:amora/core/core.dart';

import 'mock_profiles.dart';

String _at(int days, int hour, [int minute = 0]) {
  final now = DateTime.now();
  return DateTime(
    now.year,
    now.month,
    now.day + days,
    hour,
    minute,
  ).toIso8601String();
}

/// Demo records of every collection, dated relative to launch. Everyone is
/// fictional and at least 24.
final MockSeed mockSeed = {
  'self': [
    {
      'id': 'demo',
      'ownerId': 'demo',
      'birthDate': '1994-05-14T00:00:00.000',
      'gender': 'nonbinary',
      'job': 'Sound engineer',
      'home': 'Old Town',
      'intention': 'longTerm',
      'interests': ['Live music', 'Coffee', 'Cooking', 'Museums'],
      'prompts': [
        {
          'question': 'A perfect Sunday',
          'text': 'Market, soup, and a record nobody has played since 1974.',
        },
        {
          'question': 'I am weirdly good at',
          'text': 'Guessing the year a song was recorded from the drum sound.',
        },
        {
          'question': 'We will get along if',
          'text': 'You read the plaque in museums. All of it.',
        },
      ],
      'quiz': {
        'rhythm': 2,
        'weekend': 1,
        'social': 1,
        'conflict': 0,
        'money': 2,
        'home': 1,
        'family': 1,
      },
      'portrait': {'skin': 1, 'hair': 1, 'style': 3, 'top': 2, 'backdrop': 1},
    },
  ],
  'profiles': mockProfiles,
  'dates': [
    {
      'id': 'd0',
      'profileId': 'greta',
      'idea': 'Pottery drop-in, then noodles',
      'place': 'Studio 9, Mill Lane',
      'at': _at(2, 18, 30),
      'isMine': true,
      'status': 'accepted',
    },
    {
      'id': 'd1',
      'profileId': 'andre',
      'idea': 'Coffee and the late museum opening',
      'place': 'City Museum, north entrance',
      'at': _at(5, 17),
      'isMine': false,
      'status': 'proposed',
    },
    {
      'id': 'd2',
      'profileId': 'maren',
      'idea': 'Walk along the canal',
      'place': 'Lock Side bridge',
      'at': _at(-3, 15),
      'isMine': true,
      'status': 'accepted',
    },
  ],
  'safety': [
    {
      'id': 'x0',
      'kind': 'block',
      'targetId': 'victor',
      'targetName': 'Victor Hale',
      'createdAt': _at(-20, 12),
    },
  ],
};
