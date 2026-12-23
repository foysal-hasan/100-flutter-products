import 'package:cinelog/core/core.dart';

/// Streaming services known to the demo catalogue.
const demoServices = ['Lantern', 'Reelbox', 'Cinémoi'];

/// `id|title|director|release|minutes|genre|motif|colour|services|stars|cast`.
/// A release is a year and day of year, or `+n` for n days from today.
const _facts = '''
1|The Salt Line|Ines Karga|2024-64|118|drama|horizon|FF9C5B3B|L|4.3|Noor Vega:Marta;Elsa Brandt:Pilar;Tomas Hale:The buyer
2|Orbit of Small Things|Pavel Ruan|2023-120|131|sciFi|planet|FF5E4AE3|R|4.1|Imre Castell:Dov;Noor Vega:Control;June Adair:Dr. Sool
3|Room for One More|Dela Finch|2022-310|97|comedy|cabin|FFD9822B|LR|3.4|Otis Marr:Glenn;June Adair:Pia;Bao Linh:Host
4|Glass Witness|Marcus Oyelaran|2025-40|109|thriller|tower|FF8D1C3D|R|3.9|Tomas Hale:Arlo;Elsa Brandt:Det. Quist
5|Tomorrow, Lisbeth|Anneke Dahl|2021-44|104|romance|letter|FFC8558B|C|4.2|June Adair:Lisbeth;Imre Castell:Anders
6|The Kite Engineer|Haru Minase|2024-200|92|animation|kite|FF1B998B|L|4.6|Bao Linh:Teo (voice);Otis Marr:Grandfather (voice)
7|Quiet Frequency|Pavel Ruan|2026-30|125|sciFi|signal|FF2F6FD0|R|4.0|Noor Vega:Ada Wirth;Tomas Hale:The voice
8|Seven Umbrellas|Lucia Ferrand|2025-290|101|romance|umbrella|FFB5476B|LC|3.8|Imre Castell:Clerk;Elsa Brandt:Owner no. 7
9|Understudy|Marcus Oyelaran|2023-260|113|thriller|mask|FF6B1D34|L|3.7|Otis Marr:Vincent;June Adair:Claire
10|Biscuit Republic|Dela Finch|2026-150|94|comedy|bread|FFE0A030|R|3.6|Bao Linh:The President;Otis Marr:Parking officer
11|Moss|Haru Minase|2022-90|88|animation|leaf|FF4C8C3F|LC|4.4|June Adair:Moss (voice)
12|What the River Kept|Ines Karga|2020-280|127|drama|river|FF2E6E8E|C|4.2|Elsa Brandt:Inés;Tomas Hale:Father
13|The Last Projectionist|Anneke Dahl|2019-130|111|drama|beam|FF4A4E69|C|4.5|Otis Marr:Henrik;Bao Linh:The girl
14|Zero Weather|Pavel Ruan|2020-20|138|sciFi|mountain|FF3B82A0|R|3.8|Imre Castell:Lt. Ferro;Noor Vega:Maro
15|Two Left Shoes|Dela Finch|2019-200|89|comedy|road|FFE07A3F|L|3.3|June Adair:Bea;Otis Marr:Bo
16|Night Tenant|Marcus Oyelaran|2021-300|106|thriller|door|FF513252|R|4.0|Elsa Brandt:Wren;Tomas Hale:Landlord
17|Paper Ocean|Haru Minase|2020-180|95|animation|boat|FF2A7FBA|L|4.5|Bao Linh:Kai (voice);Noor Vega:The whale (voice)
18|A Table by the Window|Lucia Ferrand|2022-45|99|romance|window|FFAD5A7D|C|3.9|Noor Vega:Lucía;Imre Castell:Regular
19|Harvest of Glass|Ines Karga|2018-240|134|drama|field|FFA98238|C|4.1|Tomas Hale:Emil;Elsa Brandt:Ana
20|The Borrowed Moon|Haru Minase|2018-355|84|animation|moon|FF4B3F9B|LR|4.3|June Adair:Lio (voice)
21|Slow Dance on Mars|Lucia Ferrand|2024-14|116|romance|planet|FFD1495B|R|3.5|Imre Castell:Theo;June Adair:Commander Ruiz
22|Alibi for Two|Marcus Oyelaran|2024-300|102|thriller|road|FF394867|L|3.6|Otis Marr:Nico;Noor Vega:Sal
23|Grandmaster of Naps|Dela Finch|2024-120|91|comedy|moon|FF7C6BB0|LR|3.7|Bao Linh:Mr. Pell;Elsa Brandt:Champion
24|The Quiet Orchard|Anneke Dahl|2023-280|121|drama|leaf|FF6A7B3C|C|4.0|Elsa Brandt:Signe;Tomas Hale:Brother
25|Signal Hill|Pavel Ruan|2018-60|119|sciFi|signal|FF46507A|R|3.6|Noor Vega:Operator
26|Lighthouse for Sale|Dela Finch|+5|96|comedy|beam|FF1F8A8C||0|Otis Marr:Agent;June Adair:Buyer
27|The Weight of Rain|Ines Karga|+11|129|drama|umbrella|FF50647A||0|Noor Vega:Teresa;Imre Castell:Engineer
28|Cartographers|Haru Minase|+38|98|animation|mountain|FF2E9A74||0|Bao Linh:Wen (voice)
29|The Ninth Floor|Marcus Oyelaran|+74|108|thriller|tower|FF7A2E2E||0|Elsa Brandt:Ida;Tomas Hale:Neighbour
30|Second Spring|Anneke Dahl|-9|107|romance|field|FFCF6A87|L|4.1|June Adair:Maj;Imre Castell:Olof
''';

/// Tagline and synopsis by film id.
const _stories = {
  1: (
    'Some debts crystallise.',
    'Two sisters inherit a failing salt farm and a feud neither remembers starting. When a buyer arrives with a map their mother drew, the flats give up more than salt.',
  ),
  2: (
    'Everything grows toward something.',
    'A station gardener notices the plants are leaning toward something outside. The crew has nine days before the next supply ship, and the tomatoes are already facing the airlock.',
  ),
  3: (
    'Five guests. One key. No refunds.',
    'Five strangers book the same cabin and all refuse to leave.',
  ),
  4: (
    'She saw everything. So did he.',
    'A window cleaner sees a crime forty floors up. The witness is seen too.',
  ),
  5: (
    'Better late.',
    'Letters posted in 1968 begin arriving, one a week. The postwoman who delivers them starts to read ahead.',
  ),
  6: (
    'Hold on to the string.',
    'A boy builds a kite large enough to carry his village over the flood.',
  ),
  7: (
    'Do not answer.',
    'A radio operator on a winter island answers a call sent by herself.',
  ),
  8: (
    'Rain returns everything.',
    'A lost property clerk returns umbrellas in person, and keeps one address for last.',
  ),
  9: (
    'Know your lines.',
    'An actor takes the lead role, then the lead\'s flat, then his life.',
  ),
  10: (
    'All power to the oven.',
    'A bakery declares independence over a parking fine and finds that running a country needs more flour.',
  ),
  11: (
    'Small, soft, unafraid.',
    'The smallest creature in the forest is asked to guard it for one night.',
  ),
  12: (
    'The water remembers.',
    'A drought uncovers a drowned town, and a promise made there.',
  ),
  13: (
    'The light has to come from somewhere.',
    'On the final night of a small-town cinema, the projectionist shows the reel he was told to burn.',
  ),
  14: (
    'There is no forecast.',
    'A rescue team climbs into a storm that has not moved for eleven years.',
  ),
  15: (
    'One wedding. Wrong shoes.',
    'A best man drives four hundred miles with the only pair of shoes nobody can wear.',
  ),
  16: (
    'Rent is due.',
    'A night nurse sublets her flat by the hour and begins to find things moved.',
  ),
  17: (
    'Fold here.',
    'A girl folds a fleet of paper boats, and one of them comes back with a reply.',
  ),
  18: (
    'Reserved, every Thursday.',
    'Two people who dine alone are seated together by mistake, then on purpose.',
  ),
  19: (
    'What the hail left standing.',
    'After a hailstorm destroys the greenhouse, three generations rebuild it pane by pane.',
  ),
  20: (
    'Due back by morning.',
    'A child borrows the moon from the library and has to return it before the tide notices.',
  ),
  21: (
    'Gravity is optional.',
    'The first couple on Mars break up on day two. The mission lasts five hundred more.',
  ),
  22: (
    'One lie, shared equally.',
    'Two strangers give each other an alibi and learn why the other needed one.',
  ),
  23: (
    'He came, he sat, he dozed.',
    'A retired teacher enters the world napping championship and wakes up famous.',
  ),
  24: (
    'Nothing was said for years.',
    'Siblings who have not spoken in a decade must pick one last harvest together.',
  ),
  25: (
    'Someone is still transmitting.',
    'A decommissioned listening post picks up tomorrow\'s news.',
  ),
  26: (
    'Sea views. Some fog.',
    'An estate agent must sell a lighthouse whose keeper will not stop keeping it.',
  ),
  27: (
    'It has been raining since the wedding.',
    'An engineer and a widow argue over the dam that saved one village and drowned another.',
  ),
  28: (
    'Draw it and it exists.',
    'Two rival map-makers discover that the mountain between them moves.',
  ),
  29: (
    'The lift only goes to eight.',
    'A new tenant hears footsteps from a floor that is not on the plans.',
  ),
  30: (
    'Late blossom.',
    'A widow and a widower share an allotment, and a wall they keep forgetting to mend.',
  ),
};

const _watchlist = {
  7: 40,
  8: 25,
  9: 61,
  10: 12,
  14: 90,
  16: 33,
  25: 5,
  26: 8,
  27: 3,
  30: 20,
};
const _favourites = {1, 6, 13, 17};

DateTime _release(String code) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  if (code.startsWith('+') || code.startsWith('-')) {
    return DateTime(today.year, today.month, today.day + int.parse(code));
  }
  final [year, day] = code.split('-').map(int.parse).toList();
  return DateTime(year, 1, day);
}

final List<Json> filmSeed = [
  for (final line in _facts.trim().split('\n'))
    () {
      final f = line.split('|');
      final id = int.parse(f[0]);
      final waited = _watchlist[id];
      return {
        'id': 'f$id',
        'title': f[1],
        'director': f[2],
        'releasedOn': _release(f[3]).toIso8601String(),
        'minutes': int.parse(f[4]),
        'genre': f[5],
        'motif': f[6],
        'color': int.parse(f[7], radix: 16),
        'services': [
          for (final s in demoServices)
            if (f[8].contains(s[0])) s,
        ],
        'communityStars': double.parse(f[9]),
        'cast': [
          for (final c in f[10].split(';'))
            {'name': c.split(':')[0], 'role': c.split(':')[1]},
        ],
        'tagline': _stories[id]!.$1,
        'synopsis': _stories[id]!.$2,
        'isFavourite': _favourites.contains(id),
        'watchlistedAt': waited == null
            ? null
            : DateTime.now().subtract(Duration(days: waited)).toIso8601String(),
      };
    }(),
];
