import 'package:campnest/core/core.dart';

import '../domain/site.dart';
import '../domain/stay.dart';
import 'seed_sites.dart';

final _now = DateTime.now();

String _day(int offset) =>
    DateTime(_now.year, _now.month, _now.day + offset).toIso8601String();

/// Plots of the seeded upcoming bookings, kept free of other guests.
const _ownPlots = {'1-3', '3-14', '7-6'};

int _count = 0;

Json _booking(
  int id,
  int site,
  int plot,
  int inDays,
  int nights, {
  int guests = 2,
  int pets = 0,
  List<Extra> extras = const [],
  bool cancelled = false,
  String note = '',
}) {
  final json = siteSeed[site - 1];
  final quote = StayQuote.of(
    Campsite(
      id: '',
      name: '',
      region: '',
      about: '',
      priceCents: json['priceCents'] as int,
      amenities: const {},
      host: '',
      policy: CancellationPolicy.flexible,
      x: 0,
      y: 0,
    ),
    StayDraft(
      dates: StayDates(DateTime.parse(_day(inDays)), nights),
      guests: guests,
      pets: pets,
      plot: Plot(plot),
      extras: extras.toSet(),
    ),
  );
  return {
    'id': 'b$id',
    'siteId': 'c$site',
    'siteName': json['name'],
    'plot': plot,
    'checkIn': _day(inDays),
    'nights': nights,
    'guests': guests,
    'pets': pets,
    'extras': [for (final e in extras) e.name],
    'paidCents': quote.total,
    'code': '${4210 + id * 377}#',
    'note': note,
    'cancelled': cancelled,
    'refundCents': cancelled ? quote.total : 0,
  };
}

Json _review(
  int site,
  String author,
  int stars,
  int days,
  String text, [
  String booking = '',
]) => {
  'id': 'v${++_count}',
  'siteId': 'c$site',
  'author': author,
  'stars': stars,
  'text': text,
  'date': _day(-days),
  'bookingId': booking,
};

Json _gear(
  String name,
  String group, {
  String booking = '',
  bool packed = false,
}) => {
  'id': 'g${++_count}',
  'name': name,
  'group': group,
  'bookingId': booking,
  'packed': packed,
};

Json _meal(int day, String slot, String name, List<String> ingredients) => {
  'id': 'm${++_count}',
  'bookingId': 'b1',
  'day': day,
  'slot': slot,
  'name': name,
  'ingredients': ingredients,
};

final MockSeed mockSeed = {
  'sites': siteSeed,
  'occupancy': [
    for (var site = 1; site <= siteSeed.length; site++)
      for (var i = 0; i < 26; i++)
        if (!_ownPlots.contains('$site-${(site * 5 + i * 7) % 16 + 1}'))
          {
            'id': 'o$site-$i',
            'siteId': 'c$site',
            'plot': (site * 5 + i * 7) % 16 + 1,
            'checkIn': _day(i * 4 + (site * 3 + i) % 5 - 2),
            'nights': 2 + (site + i) % 3,
          },
  ],
  'bookings': [
    _booking(
      1,
      1,
      3,
      2,
      3,
      guests: 4,
      pets: 1,
      extras: [Extra.firewood],
      note: 'Arriving after sunset',
    ),
    _booking(2, 3, 14, 19, 2, extras: [Extra.breakfast]),
    _booking(3, 7, 6, 46, 2, guests: 3, extras: [Extra.firewood]),
    _booking(4, 5, 11, -16, 2),
    _booking(5, 4, 2, -75, 4, guests: 4, extras: [Extra.lateCheckout]),
    _booking(6, 9, 7, -118, 3),
    _booking(
      7,
      11,
      5,
      -160,
      2,
      guests: 5,
      extras: [Extra.breakfast, Extra.firewood],
    ),
    _booking(8, 2, 8, -201, 1),
    _booking(9, 12, 10, -34, 2, cancelled: true),
  ],
  'saved': [
    for (final id in ['c3', 'c10', 'c5', 'c11']) {'id': id},
  ],
  'gear': [
    _gear('First aid kit', 'Safety'),
    _gear('Head torches', 'Safety'),
    _gear('Gas stove', 'Kitchen'),
    _gear('Pot, plates and cutlery', 'Kitchen'),
    _gear('Coffee kit', 'Kitchen'),
    _gear('Rain jackets', 'Clothing'),
    _gear('Playing cards', 'Fun'),
    for (final (name, group, packed) in [
      ('First aid kit', 'Safety', true),
      ('Head torches', 'Safety', true),
      ('Gas stove', 'Kitchen', true),
      ('Pot, plates and cutlery', 'Kitchen', true),
      ('Coffee kit', 'Kitchen', false),
      ('Rain jackets', 'Clothing', true),
      ('Playing cards', 'Fun', true),
      ('Tent, poles and pegs', 'Shelter', true),
      ('Sleeping mats', 'Shelter', true),
      ('Winter sleeping bags', 'Shelter', true),
      ('Lighter and fire starters', 'Kitchen', false),
      ('Thermal layers', 'Clothing', false),
      ('Dog lead and bowls', 'Safety', false),
      ('Power bank', 'Safety', false),
    ])
      _gear(name, group, booking: 'b1', packed: packed),
  ],
  'meals': [
    _meal(0, 'dinner', 'One-pot chilli', [
      'Beans',
      'Tomatoes',
      'Onions',
      'Rice',
    ]),
    _meal(1, 'breakfast', 'Banana pancakes', ['Flour', 'Eggs', 'Bananas']),
    _meal(1, 'lunch', 'Cheese wraps', ['Tortillas', 'Cheese', 'Tomatoes']),
    _meal(1, 'dinner', 'Campfire foil potatoes', [
      'Potatoes',
      'Cheese',
      'Onions',
    ]),
    _meal(2, 'breakfast', 'Eggs and toast', ['Eggs', 'Bread']),
    _meal(2, 'dinner', 'Sausages on sticks', ['Sausages', 'Bread', 'Mustard']),
  ],
  'reviews': [
    _review(
      1,
      'Lena Fox',
      5,
      20,
      'Saw two otters from the tent. The kids still talk about it.',
    ),
    _review(
      1,
      'Hugo Lane',
      5,
      44,
      'Best riverside pitches, plot 2 is the one to get.',
    ),
    _review(
      1,
      'Dana Wolfe',
      4,
      71,
      'Lovely, but bring earplugs for the frogs.',
    ),
    _review(2, 'Tom Birch', 5, 33, 'Silence, pine smell, perfect fire pits.'),
    _review(
      2,
      'Alex Morgan',
      4,
      199,
      'Simple and peaceful. Water tap is a short walk.',
      'b8',
    ),
    _review(3, 'Priya Sen', 5, 15, 'Morning swim, hot shower, repeat.'),
    _review(3, 'Marco Vale', 5, 52, 'The cabin is worth every cent in autumn.'),
    _review(3, 'Bea Lund', 4, 90, 'Busy at weekends. Go midweek.'),
    _review(
      4,
      'Alex Morgan',
      5,
      70,
      'Fell asleep to the waves. Late check-out was a treat.',
      'b5',
    ),
    _review(4, 'Owen Pike', 4, 61, 'Sand gets everywhere, happily.'),
    _review(
      5,
      'Kaito Mori',
      5,
      28,
      'Milky Way like a photograph. Bring water, they mean it.',
    ),
    _review(5, 'Ines Cruz', 5, 80, 'Unreal skies and total quiet.'),
    _review(
      6,
      'Sofia Hale',
      4,
      100,
      'Our toddler made friends with a goat called Pudding.',
    ),
    _review(7, 'Rui Santos', 4, 40, 'Tiny, green and calm.'),
    _review(8, 'Nadia Frost', 5, 150, 'Above the clouds at breakfast.'),
    _review(9, 'Jonas Ek', 4, 66, 'Counted 41 species in a weekend.'),
    _review(10, 'Dana Wolfe', 5, 95, 'Every plot has the view. Every plot.'),
    _review(
      11,
      'Lena Fox',
      5,
      37,
      'Lanterns in the trees and cider by the fire.',
    ),
    _review(12, 'Tom Birch', 4, 58, 'The amphitheatre at dusk is magic.'),
  ],
};
