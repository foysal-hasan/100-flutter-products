import 'package:moodlight/core/core.dart';

const _activities = [
  ('friends', 'Friends', 'group', 'people'),
  ('family', 'Family', 'home', 'people'),
  ('partner', 'Date', 'heart', 'people'),
  ('exercise', 'Exercise', 'run', 'body'),
  ('nature', 'Nature', 'leaf', 'body'),
  ('sleepwell', 'Early night', 'moon', 'body'),
  ('cooking', 'Cooking', 'food', 'body'),
  ('music', 'Music', 'music', 'mind'),
  ('reading', 'Reading', 'book', 'mind'),
  ('meditation', 'Meditation', 'spa', 'mind'),
  ('gaming', 'Gaming', 'game', 'mind'),
  ('work', 'Work', 'work', 'day'),
  ('stress', 'Deadline', 'alarm', 'day'),
  ('errands', 'Errands', 'cart', 'day'),
  ('travel', 'Travel', 'plane', 'day'),
];

typedef _Pattern = (String, List<String>, List<String>, String);

const List<_Pattern> _patterns = [
  (
    'great',
    ['friends', 'music'],
    ['Joyful', 'Loved'],
    'Dinner ran late in the best way. Sam told the ferry story again.',
  ),
  (
    'good',
    ['exercise', 'sleepwell'],
    ['Focused', 'Calm'],
    'Slept eight hours and ran before breakfast.',
  ),
  ('okay', ['work'], ['Content'], 'Steady day. Cleared most of the list.'),
  (
    'good',
    ['nature', 'reading'],
    ['Calm', 'Grateful'],
    'Long walk by the reservoir, phone at home.',
  ),
  (
    'low',
    ['work', 'stress'],
    ['Anxious', 'Tired'],
    'Too many meetings, not enough quiet.',
  ),
  (
    'good',
    ['family', 'cooking'],
    ['Grateful'],
    'Video call with everyone at once while the soup simmered.',
  ),
  ('okay', ['errands'], ['Distracted'], ''),
  (
    'awful',
    ['work', 'stress'],
    ['Overwhelmed', 'Lonely'],
    'Rough one. Said very little and went to bed early.',
  ),
  (
    'great',
    ['exercise', 'nature'],
    ['Proud', 'Inspired'],
    'Reached the ridge just before sunset. Legs shaking, worth it.',
  ),
  (
    'okay',
    ['work', 'music'],
    ['Calm', 'Restless'],
    'Found a good playlist to focus with.',
  ),
  ('good', ['friends', 'gaming'], ['Content'], ''),
  (
    'good',
    ['meditation', 'reading'],
    ['Calm', 'Hopeful'],
    'Ten quiet minutes before the house woke up.',
  ),
  (
    'low',
    ['errands', 'stress'],
    ['Irritated', 'Tired'],
    'Everything took twice as long as it should.',
  ),
  (
    'great',
    ['partner', 'cooking'],
    ['Loved', 'Joyful'],
    'Made pasta from scratch. Flour everywhere.',
  ),
  ('okay', ['work', 'errands'], ['Bored'], ''),
  (
    'good',
    ['exercise', 'music'],
    ['Relieved', 'Focused'],
    'Swam forty lengths without counting once.',
  ),
  (
    'good',
    ['work'],
    ['Hopeful'],
    'The presentation went fine. Better than fine, actually.',
  ),
  (
    'okay',
    ['family', 'travel'],
    ['Tired', 'Content'],
    'Four hours on trains, but Mum had lunch waiting.',
  ),
];

final MockSeed mockSeed = {
  'moods': [
    for (var ago = 1; ago <= 330; ago++)
      if (ago < 12 || ago % 11 != 0) ..._day(ago),
  ],
  'activities': [
    for (final (id, name, icon, group) in _activities)
      {'id': id, 'name': name, 'icon': icon, 'group': group},
  ],
  'goals': [
    _goal('goal1', 'exercise', 1),
    _goal('goal2', 'reading', 1),
    _goal('goal3', 'friends', 2),
  ],
  'reflections': [
    _reflection(
      1,
      2,
      'What gave you energy today?',
      'Talking to Priya on the way home. We walked past our stop on purpose.',
    ),
    _reflection(
      2,
      5,
      'What can wait until tomorrow?',
      'The inbox. All of it. Nothing in there is on fire.',
    ),
    _reflection(
      3,
      9,
      'What are three things you are grateful for?',
      'Warm socks, a boss who listens, and the neighbour who waters the plants.',
    ),
    _reflection(
      4,
      16,
      'Which place makes you feel calm?',
      'The bench at the end of the pier, early, before the kiosk opens.',
    ),
    _reflection(
      5,
      27,
      'What are you proud of this month?',
      'I said no to the extra project and nothing bad happened.',
    ),
  ],
  'sessions': [
    _session(1, 1, 'long', 180, 'okay', 'good'),
    _session(2, 3, 'box', 192, 'low', 'okay'),
    _session(3, 6, 'even', 120, 'okay', 'okay'),
    _session(4, 10, 'box', 304, 'awful', 'low'),
    _session(5, 15, 'long', 300, 'low', 'good'),
    _session(6, 21, 'even', 60, 'good', null),
  ],
  'support': [
    {
      'id': 'support1',
      'kind': 'person',
      'title': 'Priya',
      'detail': '555 0133',
    },
    {
      'id': 'support2',
      'kind': 'person',
      'title': 'My brother Leo',
      'detail': '555 0171',
    },
    {
      'id': 'support3',
      'kind': 'thing',
      'title': 'Walk to the pier and back',
      'detail': 'Leave the phone in the bag.',
    },
    {
      'id': 'support4',
      'kind': 'thing',
      'title': 'Hot shower, clean bed',
      'detail': 'Even at seven in the evening.',
    },
    {
      'id': 'support5',
      'kind': 'thing',
      'title': 'Read my favourite entries',
      'detail': '',
    },
  ],
};

DateTime _at(int ago, int minutes) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - ago, 0, minutes);
}

/// One evening check-in, sometimes with another around noon.
List<Json> _day(int ago) => [
  if (ago % 5 == 2) _entry('noon$ago', ago, 750 + ago % 40, ago * 5 + 3),
  _entry('mood$ago', ago, 1230 + ago % 70, ago * 7 + ago ~/ 6),
];

Json _entry(String id, int ago, int minutes, int pick) {
  final (mood, activities, emotions, note) = _patterns[pick % _patterns.length];
  const energy = {'awful': 1, 'low': 2, 'okay': 3, 'good': 4, 'great': 5};
  const sleep = {
    'awful': 5.0,
    'low': 5.5,
    'okay': 7.0,
    'good': 7.5,
    'great': 8.0,
  };
  return {
    'id': id,
    'at': _at(ago, minutes).toIso8601String(),
    'mood': mood,
    'activities': activities,
    'emotions': emotions,
    'note': note,
    'energy': energy[mood],
    'sleepHours': sleep[mood]! + (ago % 3) * 0.5,
    'isFavorite': mood == 'great' && ago % 2 == 0,
  };
}

Json _goal(String id, String activity, int perWeek) => {
  'id': id,
  'activityId': activity,
  'perWeek': perWeek,
  'createdAt': _at(90, 600).toIso8601String(),
};

Json _reflection(int n, int ago, String prompt, String answer) => {
  'id': 'reflection$n',
  'prompt': prompt,
  'answer': answer,
  'at': _at(ago, 1290).toIso8601String(),
};

Json _session(
  int n,
  int ago,
  String pattern,
  int seconds,
  String before,
  String? after,
) => {
  'id': 'session$n',
  'pattern': pattern,
  'seconds': seconds,
  'at': _at(ago, 1320).toIso8601String(),
  'before': before,
  'after': after,
};
