import 'package:tablevine/core/core.dart';

import '../domain/availability.dart';
import '../domain/clock.dart';
import 'venue_seed.dart';

final DateTime _now = Clock.now();

/// `id|venue|days from today|time|party|area index|occasion|guests|note|flag`.
/// Flags: c cancelled for free, l cancelled late.
const _bookings = '''
b1|v2|1|19:30|4|0|birthday|g1,g3,g4|Small cake at the end, no singing please|
b2|v4|3|20:00|2|1|date|g1|Window side if you can|
b3|v6|8|13:00|3|0|none|g2,g5||
b4|v1|17|19:00|2|0|anniversary|g1|Ten years|
p1|v7|-3|19:00|5|0|none|g3,g4,g6||
p2|v9|-9|20:30|2|0|date|g1||
p3|v5|-16|21:00|6|1|celebration|g3,g6|New job for Sam|
p4|v2|-24|19:00|2|1|none|g1||
p5|v8|-31|20:00|4|1|business|||
p6|v10|-39|13:30|7|0|none|g2,g3||
p7|v6|-52|19:30|2|0|date|g1|Table by the vines|
p8|v12|-60|12:30|4|0|none|g3,g5||
p9|v4|-74|19:30|2|1|none|g1||
p10|v2|-88|20:00|5|0|none|g4||
p11|v1|-103|19:00|2|0|anniversary|g1||
p12|v7|-120|19:30|8|1|birthday|g2,g3,g6||
p13|v9|-139|20:00|2|0|none|g1||
c1|v3|-12|19:00|2|0|date|g1||l
c2|v5|5|21:30|4|0|none|g6|Moved to January|c
''';

final List<Json> bookingSeed = [
  for (final (i, line) in _bookings.trim().split('\n').indexed)
    _booking(i, line.split('|')),
];

Json _booking(int index, List<String> c) {
  final venue = venueSeed.firstWhere((v) => v['id'] == c[1]);
  final [hour, minute] = c[3].split(':').map(int.parse).toList();
  final at = DateTime(
    _now.year,
    _now.month,
    _now.day + int.parse(c[2]),
    hour,
    minute,
  );
  final party = int.parse(c[4]);
  final area =
      (venue['seating'] as List<Json>)[int.parse(c[5])]['name'] as String;
  final deposit = venue['depositPerGuest'] as int;
  return {
    'id': c[0],
    'reference': 'TV-${4900 - index * 13}',
    'venueId': c[1],
    'venueName': venue['name'],
    'at': at.toIso8601String(),
    'minutes': sittingMinutes(party),
    'party': party,
    'area': area,
    'createdAt': at.subtract(const Duration(days: 21)).toIso8601String(),
    'occasion': c[6],
    'guestIds': [
      for (final id in c[7].split(','))
        if (id.isNotEmpty) id,
    ],
    'note': c[8],
    'depositPerGuest': deposit,
    'freeCancelHours': venue['freeCancelHours'],
    'eventId': null,
    'eventTitle': null,
    'prepaid': 0,
    'cancelledAt': switch (c[9]) {
      'c' => _now.subtract(const Duration(days: 2)).toIso8601String(),
      'l' => at.subtract(const Duration(hours: 5)).toIso8601String(),
      _ => null,
    },
    'fee': c[9] == 'l' ? deposit * party : 0,
  };
}

/// `booking|stars|bill in cents|best dish|note`.
const _visits = '''
p2|5|9400|Comte puffs|Ate at the bar. Margaux chose all the wine and was right every time.
p3|4|28600|Rice with rabbit|Very loud, very happy. Sam cried a bit.
p4|5|8200|Ravioli with chestnut|First cold evening on the terrace, they brought blankets.
p5|3|38900|Rib steak|Good steak, rushed service. Fine for work.
p6|4|19300|Smoky aubergine|Seven people, one bill, no arguments.
p7|5|12600|Hen of the woods|Rain on the glass roof. Best table in the city.
p8|5|11800|Turnip cake|June had thirds.
p9|4|14100|Whole plaice|Cold wind, warm fish.
p10|4|21700|Tagliatelle al ragu|
p11|5|34800|Duck for two|Nine years. Same table as the first time.
p12|4|31200|Lamb biryani|Theo's allergy was handled without fuss.
p13|4|10300|Mussels|
''';

final List<Json> visitSeed = [
  for (final line in _visits.trim().split('\n')) _visit(line.split('|')),
];

Json _visit(List<String> c) {
  final booking = bookingSeed.firstWhere((b) => b['id'] == c[0]);
  return {
    'id': 'v-${c[0]}',
    'bookingId': c[0],
    'venueId': booking['venueId'],
    'at': booking['at'],
    'party': booking['party'],
    'stars': int.parse(c[1]),
    'spent': int.parse(c[2]),
    'bestDish': c[3],
    'note': c[4],
  };
}
