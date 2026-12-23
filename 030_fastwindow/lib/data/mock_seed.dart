import 'package:fastwindow/core/core.dart';

/// Length in minutes of each completed fast, latest first. Zero is a day off.
const _minutes = [
  975, 1010, 962, 880, 1002, 0, 967, 990, 790, 1055, 965, 1020, //
  0, 900, 1000, 968, 985, 1012, 845, 0, 961, 972, 1004, 930,
  995, 966, 0, 840, 858, 851, 872, 0, 845, 900, 780, 842,
];

const _feelings = ['great', 'easy', 'fine', 'hard', 'easy', 'fine', 'easy'];

const _remarks = {
  0: 'Busy morning, hardly noticed the time.',
  3: 'Broke it early for a birthday breakfast.',
  7: 'Slept badly, felt it by ten.',
  8: 'Skipped the goal on purpose. Long bike ride.',
  15: 'Tea helped in the last hour.',
  27: 'First week. Dinner a little earlier than usual.',
};

final MockSeed mockSeed = {
  'fasts': [
    {
      'id': 'active',
      'goalHours': 16,
      'start': _activeStart.toIso8601String(),
      'end': null,
    },
    for (final (i, minutes) in _minutes.indexed)
      if (minutes > 0) _completed(i, minutes),
  ],
  'notes': [
    _note(1, 'active', _activeStart.add(const Duration(hours: 3)), 'easy', ''),
    _note(
      2,
      'active',
      _activeStart.add(const Duration(hours: 9, minutes: 20)),
      'fine',
      'A bit hungry, had mint tea.',
    ),
    _note(
      3,
      'fast0',
      _end(0).subtract(const Duration(hours: 4)),
      'easy',
      'Woke up rested.',
    ),
    _note(
      4,
      'fast0',
      _end(0).subtract(const Duration(hours: 1)),
      'fine',
      'Counting the minutes to lunch.',
    ),
    _note(
      5,
      'fast7',
      _end(7).subtract(const Duration(hours: 2)),
      'hard',
      'Low energy.',
    ),
  ],
  'schedule': [
    for (var weekday = 1; weekday <= 7; weekday++)
      {
        'id': '$weekday',
        'fastHours': weekday == 5 ? 14 : 16,
        'startMinutes': weekday == 5 ? 1290 : 1200,
        'isRest': weekday == 6,
      },
  ],
  'drinks': [
    for (final (i, ml) in const [300, 250, 500, 250].indexed)
      {
        'id': 'today$i',
        'at': _sinceMidnight(0.2 + i * 0.22).toIso8601String(),
        'ml': ml,
      },
    for (var ago = 1; ago <= 27; ago++)
      for (var i = 0; i < 5 + (ago * 7) % 4; i++)
        {
          'id': 'drink$ago-$i',
          'at': _at(ago, 450 + i * 118 + ago % 9 * 4).toIso8601String(),
          'ml': const [300, 250, 500, 250, 330][(i + ago) % 5],
        },
  ],
  'meals': [
    for (var i = 0; i < 18; i++)
      if (_minutes[i] > 0) ..._meals(i),
  ],
  'challenges': [
    {
      'id': 'challenge1',
      'kind': 'fasts',
      'title': 'Ten fasts in two weeks',
      'target': 10,
      'from': _at(9, 0).toIso8601String(),
      'to': _at(-4, 0).toIso8601String(),
    },
    {
      'id': 'challenge2',
      'kind': 'waterDays',
      'title': 'Five days of enough water',
      'target': 5,
      'from': _at(12, 0).toIso8601String(),
      'to': _at(-2, 0).toIso8601String(),
    },
    {
      'id': 'challenge3',
      'kind': 'mealDays',
      'title': 'Write down every meal',
      'target': 14,
      'from': _at(40, 0).toIso8601String(),
      'to': _at(20, 0).toIso8601String(),
    },
  ],
};

final DateTime _activeStart = DateTime.now().subtract(
  const Duration(hours: 11, minutes: 24),
);

DateTime _at(int ago, int minutes) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - ago, 0, minutes);
}

/// A moment today that has already passed, at [share] of the time so far.
DateTime _sinceMidnight(double share) {
  final now = DateTime.now();
  return _at(0, ((now.hour * 60 + now.minute) * share).round());
}

DateTime _end(int index) => _at(index + 1, 725 + index % 6 * 5);

Json _completed(int index, int minutes) => {
  'id': 'fast$index',
  'goalHours': index > 26 ? 14 : 16,
  'start': _end(index).subtract(Duration(minutes: minutes)).toIso8601String(),
  'end': _end(index).toIso8601String(),
  'feeling': minutes < 900 && index < 27
      ? 'hard'
      : _feelings[index % _feelings.length],
  'note': _remarks[index] ?? '',
};

Json _note(int n, String fastId, DateTime at, String feeling, String text) => {
  'id': 'note$n',
  'fastId': fastId,
  'at': at.toIso8601String(),
  'feeling': feeling,
  'text': text,
};

const _dishes = [
  ('Lentil soup and rye bread', 'Yoghurt with berries', 'Salmon, rice, greens'),
  ('Omelette with tomatoes', 'Apple and almonds', 'Chickpea curry'),
  ('Leftover curry', 'Banana', 'Roast chicken and potatoes'),
  ('Avocado toast, two eggs', 'Dark chocolate', 'Tofu noodles'),
  ('Tuna salad', 'Hummus and carrots', 'Mushroom risotto'),
];

/// Three meals spread over the eating time after fast [index].
List<Json> _meals(int index) {
  final opens = _end(index);
  final next = index == 0 || _minutes[index - 1] == 0
      ? null
      : _end(index - 1).subtract(Duration(minutes: _minutes[index - 1]));
  final closes = index == 0
      ? _activeStart
      : next ?? opens.add(const Duration(hours: 9));
  final window = closes.difference(opens).inMinutes;
  final (lunch, snack, dinner) = _dishes[index % _dishes.length];
  return [
    for (final (i, (title, kind, share)) in [
      (lunch, 'meal', 0.06),
      (snack, 'snack', 0.5),
      (dinner, 'meal', 0.88),
    ].indexed)
      {
        'id': 'meal$index-$i',
        'at': opens
            .add(Duration(minutes: (window * share).round()))
            .toIso8601String(),
        'kind': kind,
        'title': title,
        'note': index == 0 && i == 2 ? 'With Priya on the balcony.' : '',
      },
  ];
}
