import 'package:goalpot/core/core.dart';

/// Eight active and two finished pots with half a year of deposits.
final MockSeed mockSeed = _build(DateTime.now());

MockSeed _build(DateTime now) {
  String day(int offset) =>
      DateTime(now.year, now.month, now.day + offset, 9).toIso8601String();
  var priority = 0;
  final entries = <Json>[];

  void entry(
    String goal,
    int daysAgo,
    double amount, {
    String source = 'manual',
    String note = '',
    String by = '',
  }) => entries.add({
    'id': '$goal-${entries.length}',
    'goalId': goal,
    'amount': amount,
    'date': day(-daysAgo),
    'source': source,
    'note': note,
    'by': by,
    'moveId': null,
  });

  Json goal(
    String id,
    String name,
    String icon,
    int color,
    double target,
    int age,
    int daysLeft, {
    List<(String, double, bool)> costs = const [],
    List<String> members = const [],
    bool locked = false,
    int? finished,
    String note = '',
  }) => {
    'id': id,
    'name': name,
    'icon': icon,
    'color': color,
    'target': target,
    'created': day(-age),
    'deadline': day(daysLeft),
    'note': note,
    'costs': [
      for (final (name, amount, paid) in costs)
        {'name': name, 'amount': amount, 'paid': paid},
    ],
    'members': members,
    'locked': locked,
    'priority': priority++,
    'finishedOn': finished == null ? null : day(-finished),
  };

  final goals = [
    goal(
      'g1',
      'Lisbon in spring',
      'travel',
      0xFF7C3AED,
      2400,
      120,
      95,
      note: 'Ten days with tram rides, tiles and too many custard tarts.',
      costs: [
        ('Flights', 620, true),
        ('Apartment, 9 nights', 980, false),
        ('Food and trams', 650, false),
        ('Day trip to the coast', 150, false),
      ],
      members: ['Nadia'],
    ),
    goal(
      'g2',
      'Rainy day fund',
      'shield',
      0xFF0D9488,
      6000,
      200,
      300,
      locked: true,
    ),
    goal('g3', 'New laptop', 'laptop', 0xFF2563EB, 1800, 90, 40),
    goal(
      'g4',
      'Gravel bike',
      'bike',
      0xFFEA580C,
      1500,
      80,
      150,
      costs: [
        ('Bike', 1240, false),
        ('Helmet and lights', 160, false),
        ('Lock', 100, false),
      ],
    ),
    goal('g5', 'Pottery course', 'art', 0xFFDB2777, 320, 60, 20),
    goal(
      'g6',
      'House deposit',
      'home',
      0xFFB45309,
      30000,
      360,
      1100,
      locked: true,
      members: ['Jonas'],
    ),
    goal(
      'g7',
      "Mum's 60th",
      'gift',
      0xFFE11D48,
      450,
      50,
      64,
      members: ['Imani', 'Leo'],
    ),
    goal('g8', 'Concert weekend', 'music', 0xFF4F46E5, 380, 40, 120),
    goal(
      'g9',
      'Standing desk',
      'home',
      0xFF0D9488,
      540,
      260,
      -40,
      finished: 38,
    ),
    goal(
      'g10',
      'Hiking boots',
      'bike',
      0xFFB45309,
      210,
      190,
      -110,
      finished: 105,
    ),
  ];

  for (final (ago, amount) in const [(118, 400.0), (88, 450.0), (58, 400.0)]) {
    entry('g1', ago, amount);
  }
  entry('g1', 30, -120, note: 'Travel insurance');
  entry('g1', 21, 200, by: 'Nadia');
  entry('g1', 3, 300);
  for (final (ago, amount) in const [
    (195, 900.0),
    (140, 800.0),
    (80, 900.0),
    (12, 350.0),
  ]) {
    entry('g2', ago, amount);
  }
  for (var month = 3; month > 0; month--) {
    entry('g2', month * 30 + 4, 50, source: 'auto');
  }
  for (final (ago, amount) in const [(85, 300.0), (45, 250.0), (9, 200.0)]) {
    entry('g3', ago, amount);
  }
  for (final (ago, amount) in const [(76, 200.0), (40, 260.0), (6, 180.0)]) {
    entry('g4', ago, amount);
  }
  for (var week = 9; week > 0; week--) {
    entry('g4', week * 7 - 2, 15, source: 'auto');
  }
  entry('g5', 55, 160);
  entry('g5', 14, 160);
  for (final (ago, amount) in const [
    (350, 3500.0),
    (200, 2800.0),
    (70, 3100.0),
    (1, 400.0),
  ]) {
    entry('g6', ago, amount);
  }
  entry('g6', 65, 2500, by: 'Jonas');
  entry('g7', 48, 60);
  entry('g7', 33, 50, by: 'Imani');
  entry('g7', 20, 60);
  entry('g7', 11, 75, by: 'Leo');
  for (final (ago, amount, note) in const [
    (35, 0.60, 'Corner Bakery'),
    (29, 1.20, 'Metro kiosk'),
    (24, 0.45, 'Fern & Field Market'),
    (19, 0.80, 'Copper Kettle Cafe'),
    (13, 1.65, 'Second Spin Records'),
    (8, 0.35, 'Corner Bakery'),
    (4, 1.10, 'Noodle Harbour'),
  ]) {
    entry('g8', ago, amount, source: 'roundUp', note: note);
  }
  entry('g8', 26, 45);
  entry('g8', 17, 4.50, source: 'habit', note: 'Coffee to go');
  entry('g8', 5, 4.50, source: 'habit', note: 'Coffee to go');
  for (final ago in const [250, 190, 130, 70]) {
    entry('g9', ago, 135);
  }
  entry('g10', 180, 110);
  entry('g10', 125, 100);

  Json rule(
    String id,
    String goal,
    String kind,
    double amount, {
    String label = '',
    String cadence = 'monthly',
    int? nextIn,
    double step = 0,
    int multiplier = 1,
    bool paused = false,
  }) => {
    'id': id,
    'goalId': goal,
    'kind': kind,
    'amount': amount,
    'label': label,
    'cadence': cadence,
    'nextOn': nextIn == null ? null : day(nextIn),
    'anchorDay': DateTime(now.year, now.month, now.day + (nextIn ?? 0)).day,
    'step': step,
    'multiplier': multiplier,
    'paused': paused,
  };

  return {
    'goals': goals,
    'entries': entries,
    'rules': [
      rule('r1', 'g2', 'schedule', 50, nextIn: 26),
      rule('r2', 'g4', 'schedule', 15, cadence: 'weekly', nextIn: 2),
      rule('r3', 'g3', 'schedule', 90, cadence: 'fortnightly', nextIn: -1),
      rule(
        'r4',
        'g7',
        'schedule',
        5,
        label: 'Ladder',
        cadence: 'weekly',
        nextIn: 4,
        step: 1,
      ),
      rule('r5', 'g6', 'schedule', 400, nextIn: 9, paused: true),
      rule('r6', 'g8', 'roundUp', 1),
      rule('r7', 'g8', 'habit', 4.5, label: 'Coffee to go'),
      rule('r8', 'g1', 'habit', 18, label: 'Lunch out'),
      rule('r9', 'g5', 'habit', 12, label: 'Taxi ride'),
    ],
  };
}
