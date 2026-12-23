import 'package:pulsefit/core/core.dart';

import 'exercise_seed.dart';

(String, String, String, double, List<String>) _move(String name) =>
    exerciseSeed.firstWhere((m) => m.$1 == name);

DateTime _daysAgo(int days, [int hour = 18, int minute = 10]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - days, hour, minute);
}

Json _program(
  String id,
  String title,
  String level,
  String focus,
  int color,
  String summary,
  List<String> moves, {
  int sets = 3,
  int reps = 10,
  int rest = 60,
  bool custom = false,
}) => {
  'id': id,
  'title': title,
  'level': level,
  'focus': focus,
  'color': color,
  'summary': summary,
  'custom': custom,
  'exercises': [
    for (final name in moves)
      {
        'name': name,
        'muscle': _move(name).$2,
        'sets': sets,
        'reps': reps,
        'weight': _move(name).$4,
        'rest': rest,
      },
  ],
};

final List<Json> _programs = [
  _program(
    'p1',
    'Push Power',
    'Intermediate',
    'Strength',
    0xFFE5383B,
    'Heavy pressing first, then volume for chest, shoulders and triceps.',
    ['Bench press', 'Shoulder press', 'Incline press', 'Triceps dip'],
    reps: 8,
    rest: 90,
  ),
  _program(
    'p2',
    'Pull Theory',
    'Intermediate',
    'Strength',
    0xFF7048E8,
    'Pull from the floor, then rows and chins for a thick back.',
    ['Deadlift', 'Barbell row', 'Pull-up', 'Biceps curl'],
    reps: 8,
    rest: 90,
  ),
  _program(
    'p3',
    'Leg Forge',
    'Advanced',
    'Strength',
    0xFFE8590C,
    'A demanding lower-body day built around the squat.',
    ['Back squat', 'Romanian deadlift', 'Walking lunge', 'Calf raise'],
    rest: 90,
  ),
  _program(
    'p4',
    'Twelve-Minute Burn',
    'Beginner',
    'Conditioning',
    0xFFD6336C,
    'Three moves, short rests, no excuses. Fits in a lunch break.',
    ['Kettlebell swing', 'Burpee', 'Plank hold'],
    reps: 12,
    rest: 30,
  ),
  _program(
    'p5',
    'Core Circuit',
    'Beginner',
    'Core',
    0xFF1098AD,
    'Anti-extension and flexion work for a trunk that supports big lifts.',
    ['Plank hold', 'Hanging knee raise', 'Cable crunch'],
    reps: 12,
    rest: 30,
  ),
  _program(
    'p6',
    'Full Body Base',
    'Beginner',
    'Strength',
    0xFF2B8A3E,
    'The four patterns every beginner should own, in under 30 minutes.',
    ['Back squat', 'Bench press', 'Barbell row', 'Plank hold'],
  ),
  _program(
    'p7',
    'Engine Room',
    'Advanced',
    'Conditioning',
    0xFF1C7ED6,
    'High-rep intervals that build work capacity.',
    ['Kettlebell swing', 'Burpee', 'Walking lunge', 'Hanging knee raise'],
    sets: 4,
    reps: 15,
    rest: 30,
  ),
  _program(
    'p8',
    'Hotel Gym',
    'Beginner',
    'Strength',
    0xFF1098AD,
    'My travel fallback: dumbbells and a cable stack.',
    ['Incline press', 'Lat pulldown', 'Lateral raise', 'Triceps pushdown'],
    reps: 12,
    custom: true,
  ),
];

/// Days before today on which each program of the weekly plan falls.
const _split = {0: 'p1', 2: 'p5', 3: 'p3', 5: 'p2'};
const _missed = {17, 30};
const _notes = {
  2: 'Short on time but every hold felt solid.',
  3: 'Squats moved fast. Belt on for the last set.',
  12: 'Grip gave out before my back did. Try chalk next week.',
  21: 'Shoulder a little tight, warmed up for longer.',
};

Json _workout(int daysAgo) {
  final program = _programs.firstWhere((p) => p['id'] == _split[daysAgo % 7]);
  final weeksAgo = daysAgo ~/ 7;
  final exercises = (program['exercises'] as List<Json>);
  return {
    'id': 'w$daysAgo',
    'title': program['title'],
    'programId': program['id'],
    'date': _daysAgo(
      daysAgo,
      daysAgo % 5 == 0 ? 7 : 18,
      (daysAgo * 7) % 50,
    ).toIso8601String(),
    'seconds': 60 * (17 + exercises.length * 3 + daysAgo % 9),
    'effort': 2 + daysAgo % 4,
    'notes': _notes[daysAgo] ?? '',
    'sets': [
      for (final (i, e) in exercises.indexed) ...[
        if (i == 0 && (e['weight'] as double) >= 40)
          {'exercise': e['name'], 'weight': 40.0, 'reps': 10, 'warmUp': true},
        for (var set = 0; set < 3; set++)
          {
            'exercise': e['name'],
            // Lifts climbed by one step every other week.
            'weight': (e['weight'] as double) == 0
                ? 0.0
                : (e['weight'] as double) - ((weeksAgo + i) ~/ 2) * 2.5 + 5,
            'reps':
                (e['reps'] as int) -
                (set == 2 && (daysAgo + i) % 3 == 0 ? 1 : 0),
          },
      ],
    ],
  };
}

final MockSeed mockSeed = {
  'programs': _programs,
  'exercises': [
    for (final (i, m) in exerciseSeed.indexed)
      {
        'id': 'm$i',
        'name': m.$1,
        'muscle': m.$2,
        'equipment': m.$3,
        'cues': m.$5,
        'custom': false,
      },
    {
      'id': 'mc1',
      'name': 'Sandbag carry',
      'muscle': 'Full body',
      'equipment': 'Bodyweight',
      'cues': ['Hug the bag high on the chest', 'Short quick steps'],
      'custom': true,
    },
  ],
  'workouts': [
    for (var day = 1; day <= 62; day++)
      if (_split.containsKey(day % 7) && !_missed.contains(day)) _workout(day),
  ],
  'plan': [
    for (final MapEntry(:key, :value) in _split.entries)
      {
        'id': 'day${_daysAgo(key).weekday}',
        'weekday': _daysAgo(key).weekday,
        'programId': value,
        'since': _daysAgo(62).toIso8601String(),
        'skipped': <String>[],
      },
  ],
  'body': [
    for (final (i, w) in const [
      79.6, 79.9, 80.1, 80.0, 80.6, 80.9, 81.2, 81.0, 81.5, 81.9, 82.3, 82.6, //
    ].indexed)
      {
        'id': 'b$i',
        'date': _daysAgo(i * 6 + 1, 7, 5).toIso8601String(),
        'weight': w,
        'bodyFat': i.isEven ? 17.2 + i * 0.18 : null,
        'waist': i % 4 == 0 ? 84.0 + i * 0.3 : null,
      },
  ],
};
