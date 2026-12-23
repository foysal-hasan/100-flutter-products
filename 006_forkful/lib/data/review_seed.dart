import 'package:forkful/core/core.dart';

import '../domain/clock.dart';

/// `restaurant|author|stars|days ago|comment|tags|order`, one per line.
const _table = '''
r1|Maya Fernsby|5|1|The burnt onion jam is the whole reason I order here.|Tasty, Still hot|
r1|Tomas Lindqvist|5|4|Bun held together for the entire bike ride. Impressive.|Well packed|
r1|Priya Raman|4|8|Great burger, fries could be crispier on arrival.|Tasty|
r1|Jonah Adeyemi|3|15|Good food but it took ten minutes longer than promised.|Slow|
r2|Elise Marchetti|5|2|Closest thing to a proper oven pizza at home.|Tasty, Good value|
r2|Owen Blackwood|4|6|Order the hot honey. Always order the hot honey.|Tasty|
r2|Hana Sato|5|12|Reheated beautifully the next morning, not that much survived.|Generous portions|
r3|Lucas Ferreira|5|1|Broth travels in its own flask-like cup. Noodles were not soggy.|Well packed, Still hot|
r3|Nadia Petrov|5|5|Best donburi in the area by a distance.|Tasty|
r3|Theo Grant|4|9|Pricey, but you can taste why.|Overpriced|
r4|Amara Okafor|5|3|Biryani for two fed three of us.|Generous portions|
r4|Ben Whitlock|4|10|Fiery means fiery. You were warned and so was I.|Tasty|
r5|Isla Campbell|4|2|My default weekday lunch.|Good value|
r6|Mateo Rivas|5|1|Consomme arrived hot at 1am. Heroes.|Still hot, Tasty|
r6|Freya Nilsson|4|7|Mushroom al pastor beats the pork, and I eat pork.|Tasty|
r7|Caleb Wong|4|4|Pillowy bao. Dumplings leaked a little oil.|Spilled|
r8|Zara Hussain|4|3|Fast and exactly what it says.|Good value|
r8|Miles Carter|3|11|Fries were cold but the burger was not.|Arrived cold|
r9|Clara Voss|5|6|Very thin, very crisp, very gone.|Tasty|
r10|Yusuf Demir|5|2|Flatbread wrapped separately so it stays soft. Thoughtful.|Well packed|
r10|Greta Holm|5|9|Mezze box is a full dinner for two.|Generous portions|
r11|Daniel Osei|5|5|Still crunchy after half an hour. Witchcraft.|Tasty, Still hot|
r12|Rosa Delgado|5|1|Pancakes on a Sunday without getting dressed.|Tasty|
r13|Henrik Dahl|4|14|Beautiful fish. Long wait, as advertised.|Slow|
r14|Mei Tanaka|5|3|Herbs in a separate bag, broth boiling. Perfect.|Well packed|
r10|Alex Morgan|5|5|Lemon potatoes. That is the review.|Tasty|o98
r2|Alex Morgan|4|9|Solid as always, crust slightly soft this time.|Good value|o97
''';

final List<Json> reviewSeed = [
  for (final (i, line) in _table.trim().split('\n').indexed)
    _review('w$i', line.split('|')),
];

Json _review(String id, List<String> cells) => {
  'id': id,
  'restaurantId': cells[0],
  'author': cells[1],
  'stars': int.parse(cells[2]),
  'comment': cells[4],
  'tags': cells[5].split(', '),
  'orderId': cells[6].isEmpty ? null : cells[6],
  'createdAt': Clock.now()
      .subtract(Duration(days: int.parse(cells[3]), hours: 3))
      .toIso8601String(),
};
