import 'package:trailmark/core/core.dart';

import '../domain/trail.dart';
import 'seed_trails.dart';

final _now = DateTime.now();

String _ago(int days, [int hour = 9, int minute = 0]) {
  final at = DateTime(_now.year, _now.month, _now.day - days, hour, minute);
  return (at.isAfter(_now) ? _now : at).toIso8601String();
}

String _ahead(int days, int hour, [int minute = 0]) => DateTime(
  _now.year,
  _now.month,
  _now.day + days,
  hour,
  minute,
).toIso8601String();

int _count = 0;

Json _hike(
  int trail,
  int days,
  int minutes,
  int effort, {
  String note = '',
  double? cutAt,
}) {
  final json = trailSeed.firstWhere((t) => t['id'] == 't$trail');
  final km = (json['km'] as num).toDouble();
  final model = Trail(
    id: '',
    name: '',
    region: '',
    about: '',
    km: km,
    difficulty: Difficulty.easy,
    elevation: [for (final v in json['elevation'] as List<int>) v.toDouble()],
  );
  final walked = cutAt ?? km;
  return {
    'id': 'h${++_count}',
    'trailId': 't$trail',
    'trailName': json['name'],
    'km': walked,
    'gain': model.gainUntil(walked).roundToDouble(),
    'summit': model.summit,
    'minutes': minutes,
    'date': _ago(days),
    'effort': effort,
    'note': note,
    'finished': cutAt == null,
  };
}

Json _review(
  int trail,
  String author,
  int stars,
  int days,
  String text, {
  bool mine = false,
}) => {
  'id': 'v${++_count}',
  'trailId': 't$trail',
  'author': author,
  'stars': stars,
  'text': text,
  'date': _ago(days, 18),
  'mine': mine,
};

Json _report(int trail, String status, String author, int days, String note) =>
    {
      'id': 'c${++_count}',
      'trailId': 't$trail',
      'status': status,
      'author': author,
      'date': _ago(days, 16),
      'note': note,
      'mine': false,
    };

final MockSeed mockSeed = {
  'trails': trailSeed,
  'lists': [
    {
      'id': 'favourites',
      'name': 'Favourites',
      'trailIds': ['t3', 't11', 't2', 't9'],
    },
    {
      'id': 'l1',
      'name': 'With the kids',
      'trailIds': ['t7', 't1', 't13'],
    },
    {
      'id': 'l2',
      'name': 'Summer big days',
      'trailIds': ['t10', 't2', 't8'],
    },
  ],
  'plans': [
    {
      'id': 'p1',
      'trailId': 't11',
      'start': _ahead(2, 7, 30),
      'people': 2,
      'note': 'Meet Jonas at the layby',
      'packed': ['Charged phone', 'First aid kit'],
    },
    {
      'id': 'p2',
      'trailId': 't4',
      'start': _ahead(10, 10),
      'people': 3,
      'note': '',
      'packed': <String>[],
    },
    {
      'id': 'p3',
      'trailId': 't5',
      'start': _ahead(24, 13),
      'people': 1,
      'note': 'Bring the good camera',
      'packed': <String>[],
    },
  ],
  'hikes': [
    _hike(1, 1, 68, 2, note: 'Frost on the ferns, robins everywhere.'),
    _hike(3, 4, 95, 2),
    _hike(5, 9, 82, 3, note: 'Falls in full flow after the rain.'),
    _hike(4, 18, 205, 4, note: 'Wind on the ridge kept us moving.'),
    _hike(11, 24, 118, 3),
    _hike(1, 37, 74, 2),
    _hike(13, 45, 80, 1, note: 'Bakery stop. Twice.'),
    _hike(
      2,
      66,
      375,
      5,
      note: 'Summit in cloud, then it opened for ten minutes.',
    ),
    _hike(9, 78, 110, 2),
    _hike(
      8,
      92,
      190,
      5,
      cutAt: 5.1,
      note: 'Turned back at the chains, rock was wet.',
    ),
    _hike(12, 98, 185, 4),
    _hike(5, 130, 85, 3),
    _hike(7, 141, 50, 1, note: 'Found all twelve animals.'),
    _hike(6, 156, 290, 4),
  ],
  'challenges': [
    {
      'id': 'ch1',
      'title': '${Fmt.pattern('MMMM', _now)} 25 km',
      'kind': 'distance',
      'target': 25,
      'start': DateTime(_now.year, _now.month).toIso8601String(),
      'end': DateTime(_now.year, _now.month + 1, 0).toIso8601String(),
      'joined': true,
    },
    {
      'id': 'ch2',
      'title': 'Winter thousand',
      'kind': 'climb',
      'target': 1000,
      'start': _ago(20),
      'end': _ahead(40, 0),
      'joined': true,
    },
    {
      'id': 'ch3',
      'title': 'Five in five weeks',
      'kind': 'hikes',
      'target': 5,
      'start': _ago(6),
      'end': _ahead(29, 0),
      'joined': false,
    },
    {
      'id': 'ch4',
      'title': 'Autumn colours',
      'kind': 'hikes',
      'target': 4,
      'start': _ago(110),
      'end': _ago(30),
      'joined': true,
    },
  ],
  'conditions': [
    _report(
      11,
      'icy',
      'Tom Birch',
      1,
      'Ice on the last 300 m to the beacon. Spikes helped.',
    ),
    _report(
      1,
      'muddy',
      'Owen Pike',
      3,
      'Soft near the second bridge, fine with boots.',
    ),
    _report(4, 'clear', 'Marco Vale', 5, 'Dry all the way, cold wind on top.'),
    _report(
      5,
      'blocked',
      'Ines Cruz',
      6,
      'Fallen beech across the path after the lower falls. Easy to climb over.',
    ),
    _report(
      2,
      'closed',
      'Lodge wardens',
      8,
      'Closed above the hut until the avalanche risk drops.',
    ),
    _report(3, 'clear', 'Priya Sen', 10, 'Lovely and firm underfoot.'),
    _report(9, 'muddy', 'Nadia Frost', 40, 'Boggy by the lighthouse.'),
  ],
  'reviews': [
    _review(
      1,
      'Nadia Frost',
      5,
      6,
      'Perfect Sunday morning walk. The meadow was full of flowers.',
    ),
    _review(
      1,
      'Owen Pike',
      4,
      12,
      'Lovely and quiet, a little muddy near the second bridge.',
    ),
    _review(
      2,
      'Kaito Mori',
      5,
      70,
      'Hard work but the view is unreal. Start before seven.',
    ),
    _review(2, 'Bea Lund', 4, 84, 'Poles help a lot on the scree.'),
    _review(
      2,
      'Alex Morgan',
      5,
      65,
      'Clouds parted at the top. Worth every step.',
      mine: true,
    ),
    _review(3, 'Priya Sen', 5, 30, 'Swam twice. Great for families.'),
    _review(3, 'Hugo Lane', 4, 52, 'Busy after ten, magic before.'),
    _review(4, 'Marco Vale', 4, 36, 'Windy on top, so bring a shell.'),
    _review(
      5,
      'Ines Cruz',
      5,
      42,
      'The falls are much bigger than they look in photos.',
    ),
    _review(5, 'Sofia Hale', 4, 60, 'Short but it bites.'),
    _review(6, 'Tom Birch', 4, 48, 'Long but never steep. Check the last bus.'),
    _review(7, 'Lena Fox', 5, 21, 'Our four-year-old walked the whole thing.'),
    _review(8, 'Kaito Mori', 5, 95, 'Best chains in the region.'),
    _review(8, 'Dana Wolfe', 3, 101, 'Too crowded on the ledge at midday.'),
    _review(9, 'Nadia Frost', 4, 60, 'Saw nine seals and had excellent cake.'),
    _review(10, 'Rui Santos', 5, 120, 'The best day out in the Teeth.'),
    _review(11, 'Jonas Ek', 5, 15, 'Sunrise from the beacon. Go.'),
    _review(12, 'Bea Lund', 4, 88, 'Knees will know about it.'),
    _review(13, 'Hugo Lane', 4, 33, 'Flat, pretty and there is a bakery.'),
    _review(14, 'Dana Wolfe', 5, 110, 'Bring dry socks for the pools.'),
  ],
};
