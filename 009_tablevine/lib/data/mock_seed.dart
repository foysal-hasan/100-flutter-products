import 'package:tablevine/core/core.dart';

import '../domain/clock.dart';
import 'booking_seed.dart';
import 'venue_seed.dart';

final DateTime _now = Clock.now();

DateTime _day(int offset, [int hour = 0, int minute = 0]) =>
    DateTime(_now.year, _now.month, _now.day + offset, hour, minute);

final MockSeed mockSeed = {
  'venues': venueSeed,
  'bookings': bookingSeed,
  'visits': visitSeed,
  'guests': [
    for (final (id, name, needs, note) in const [
      ('g1', 'Nadia Morgan', ['Vegetarian'], 'Prefers a corner table'),
      (
        'g2',
        'Theo Lindholm',
        ['Nut allergy'],
        'Carries a pen, still tell the kitchen',
      ),
      ('g3', 'Ruth Abara', <String>[], 'Always early'),
      (
        'g4',
        'Marco Ferri',
        ['Gluten free'],
        'Knows more about wine than the list',
      ),
      ('g5', 'June Park', ['Pregnant'], ''),
      ('g6', 'Sam Okafor', <String>[], 'Hates coriander'),
    ])
      {'id': id, 'name': name, 'needs': needs, 'note': note},
  ],
  'alerts': [
    _alert('a1', 'v9', 1, 2, 18, 21, 9),
    _alert('a4', 'v3', 3, 2, 18, 21, 5),
    _alert('a2', 'v1', 10, 6, 19, 20, 3),
    _alert('a3', 'v11', -4, 2, 18, 20, 20),
  ],
  'events': [
    _event(
      'e1',
      'v2',
      'Pasta by hand',
      'Roll, cut and fill three shapes with Luca, then eat everything you made.',
      [
        'A glass of something cold',
        'Tagliatelle, ravioli and orecchiette',
        'Dinner at the long table',
      ],
      _day(4, 18),
      180,
      8500,
      14,
      9,
    ),
    _event(
      'e2',
      'v3',
      'First snow omakase',
      'Fourteen courses built around winter fish. One night only.',
      [
        'Clear soup',
        'Seven pieces of nigiri',
        'Charcoal course',
        'Yuzu and rice',
      ],
      _day(9, 19),
      165,
      21000,
      12,
      10,
    ),
    _event(
      'e3',
      'v9',
      'Oysters and thunder',
      'Six oysters, six pet-nats and a very relaxed explanation of what those are.',
      ['Six regions side by side', 'Bread, butter, repeat'],
      _day(6, 17, 30),
      120,
      5500,
      20,
      20,
    ),
    _event(
      'e4',
      'v6',
      'Winter garden supper',
      'A shared table in the greenhouse, heaters on, lights low.',
      [
        'Garden broth',
        'Whole roasted squash',
        'Cheese from the next farm',
        'Plum cake',
      ],
      _day(12, 19),
      180,
      6800,
      24,
      11,
    ),
    _event(
      'e5',
      'v8',
      'Four steaks, one question',
      'The same cut aged 14, 28, 40 and 60 days. Decide for yourself.',
      ['Martini on arrival', 'The tasting', 'Whatever you liked best, again'],
      _day(17, 19, 30),
      150,
      11000,
      16,
      12,
    ),
    _event(
      'e6',
      'v7',
      'Biryani night',
      'Three regional biryanis, opened at the table one after another.',
      ['Coastal starters', 'Lucknow, Hyderabad, Malabar', 'Kulfi trolley'],
      _day(20, 19),
      150,
      4800,
      30,
      8,
    ),
    _event(
      'e7',
      'v12',
      'Duck, start to finish',
      'Pancakes, stir fry and soup from one very good duck per table.',
      ['Carving at the table', 'Three courses of duck', 'Egg tarts'],
      _day(26, 18, 30),
      150,
      5200,
      32,
      14,
    ),
  ],
};

Json _alert(
  String id,
  String venue,
  int inDays,
  int party,
  int from,
  int to,
  int createdAgo,
) => {
  'id': id,
  'venueId': venue,
  'day': _day(inDays).toIso8601String(),
  'party': party,
  'fromHour': from,
  'toHour': to,
  'createdAt': _day(-createdAgo, 9).toIso8601String(),
};

Json _event(
  String id,
  String venue,
  String title,
  String summary,
  List<String> programme,
  DateTime at,
  int minutes,
  int price,
  int capacity,
  int sold,
) => {
  'id': id,
  'venueId': venue,
  'title': title,
  'summary': summary,
  'programme': programme,
  'at': at.toIso8601String(),
  'minutes': minutes,
  'price': price,
  'capacity': capacity,
  'sold': sold,
};
