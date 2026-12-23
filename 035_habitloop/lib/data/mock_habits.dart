import 'package:habitloop/core/core.dart';

/// ISO date [daysAgo] days before today.
String mockDay(int daysAgo) {
  final now = DateTime.now();
  return DateTime(
    now.year,
    now.month,
    now.day - daysAgo,
  ).toIso8601String().substring(0, 10);
}

int _weekday(int daysAgo) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - daysAgo).weekday;
}

/// Whether the seeded running habit was done.
bool ranOn(int daysAgo) =>
    const {2, 4, 6, 7}.contains(_weekday(daysAgo)) && daysAgo % 13 != 5;

int _nextId = 0;

/// [amount] gives the logged amount for each past day, zero for none.
Json _habit(
  String name,
  String icon,
  int color,
  int Function(int daysAgo) amount, {
  String kind = 'check',
  int target = 1,
  String unit = '',
  Json schedule = const {
    'type': 'weekdays',
    'days': [1, 2, 3, 4, 5, 6, 7],
    'count': 0,
  },
  String part = 'anytime',
  String cue = '',
  int age = 130,
  int today = 0,
  List<int> skips = const [],
  bool archived = false,
}) {
  final n = ++_nextId;
  return {
    'id': 'h$n',
    'name': name,
    'icon': icon,
    'color': color,
    'kind': kind,
    'target': target,
    'unit': unit,
    'schedule': schedule,
    'part': part,
    'cue': cue,
    'createdAt': mockDay(age),
    'log': {
      if (today > 0) mockDay(0): today,
      for (var i = 1; i <= age; i++)
        if (!skips.contains(i) && amount(i) > 0) mockDay(i): amount(i),
    },
    'skips': [for (final i in skips) mockDay(i)],
    'position': n,
    'archived': archived,
  };
}

Json _on(List<int> days) => {'type': 'weekdays', 'days': days, 'count': 0};
Json _perWeek(int count) => {
  'type': 'perWeek',
  'days': const <int>[],
  'count': count,
};

/// One day in [n] is missed.
int Function(int) _missing(int n, [int amount = 1]) =>
    (i) => i % n == n - 1 ? 0 : amount;

final List<Json> mockHabits = [
  _habit(
    'Drink water',
    'water',
    0xFF0284C7,
    (i) => i % 13 == 12 ? 5 : 8,
    kind: 'amount',
    target: 8,
    unit: 'glasses',
    cue: 'With every meal and break',
    today: 5,
  ),
  _habit(
    'Morning run',
    'run',
    0xFFEA580C,
    (i) => ranOn(i) ? 1 : 0,
    schedule: _on([2, 4, 6, 7]),
    part: 'morning',
    cue: 'Shoes by the door',
    skips: [19],
  ),
  _habit(
    'Read',
    'read',
    0xFF7C3AED,
    (i) => i % 21 == 20 ? 6 : 20 + i % 9,
    kind: 'amount',
    target: 20,
    unit: 'pages',
    part: 'evening',
    cue: 'After brushing my teeth',
  ),
  _habit(
    'Meditate',
    'meditate',
    0xFF0D9488,
    _missing(66),
    part: 'morning',
    cue: 'Before the first coffee',
    today: 1,
  ),
  _habit('In bed by eleven', 'sleep', 0xFF4F46E5, _missing(4), part: 'evening'),
  _habit(
    'Practise guitar',
    'music',
    0xFFDB2777,
    (i) => const {1, 3, 6}.contains(_weekday(i)) && i % 17 != 2 ? 1 : 0,
    schedule: _perWeek(3),
    part: 'evening',
    cue: 'While dinner is in the oven',
  ),
  _habit(
    'Cook at home',
    'food',
    0xFFD97706,
    (i) => _weekday(i) <= 5 && i % 7 != 6 ? 1 : 0,
    schedule: _on([1, 2, 3, 4, 5]),
    part: 'afternoon',
    today: 1,
  ),
  _habit(
    'Coffee',
    'coffee',
    0xFF92400E,
    (i) => i % 6 == 5 ? 3 : i % 3,
    kind: 'limit',
    target: 2,
    unit: 'cups',
    today: 1,
    age: 60,
  ),
  _habit(
    'Water the plants',
    'plant',
    0xFF15803D,
    (i) => (90 - i) % 3 == 0 && i % 20 != 0 ? 1 : 0,
    schedule: {'type': 'interval', 'days': const <int>[], 'count': 3},
    age: 90,
  ),
  _habit(
    'Learn Portuguese',
    'study',
    0xFF2563EB,
    (i) => _weekday(i) <= 5 && i % 11 != 10 ? 1 : 0,
    schedule: _on([1, 2, 3, 4, 5]),
    part: 'morning',
    cue: 'On the train',
    today: 1,
    age: 45,
  ),
  _habit(
    'Cold shower',
    'water',
    0xFF64748B,
    _missing(3),
    part: 'morning',
    age: 120,
    archived: true,
  ),
];
