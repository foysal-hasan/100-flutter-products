import 'package:showtime/core/core.dart';

import 'seed_movies.dart';

Json _cinema(
  String id,
  String name,
  String address,
  double kilometres,
  int color,
  List<String> amenities,
) => {
  'id': id,
  'name': name,
  'address': address,
  'kilometres': kilometres,
  'color': color,
  'amenities': amenities,
};

final List<Json> seedCinemas = [
  _cinema('c1', 'Orpheum Riverside', '12 Quay Street', 1.2, 0xFF7C3AED, [
    'Giant XL',
    'Bar',
    'Step-free access',
    'Parking',
  ]),
  _cinema('c2', 'The Lumen', '88 Mercer Lane', 2.6, 0xFFDB2777, [
    'Recliners',
    'Kitchen',
    'Step-free access',
  ]),
  _cinema(
    'c3',
    'Northgate Picturehouse',
    '3 Northgate Square',
    4.1,
    0xFF0284C7,
    ['3D', 'Family screenings', 'Parking'],
  ),
  _cinema('c4', 'Sable Street Studio', '41 Sable Street', 5.3, 0xFF047857, [
    'Recliners',
    'Hearing loop',
    'Late shows',
  ]),
  _cinema('c5', 'Harbour Nine', '9 Dock Road', 8.7, 0xFFC2410C, [
    'Giant XL',
    '3D',
    'Parking',
    'Arcade',
  ]),
];

const _formats = {
  'c1': ['xl', 'standard', 'standard', 'recliner'],
  'c2': ['recliner', 'recliner', 'standard', 'standard'],
  'c3': ['threeD', 'standard', 'standard', 'standard'],
  'c4': ['recliner', 'standard', 'standard', 'standard'],
  'c5': ['xl', 'threeD', 'standard', 'standard'],
};

/// A week of programming. Each screen runs one film a day, with 25 minutes
/// between shows and starts rounded up to five minutes.
final List<Json> seedScreenings = () {
  final now = DateTime.now();
  final showing = seedMovies.take(10).toList();
  final result = <Json>[];
  for (var offset = 0; offset < 7; offset++) {
    for (final (c, entry) in _formats.entries.indexed) {
      for (final (s, format) in entry.value.indexed) {
        final film = showing[(offset ~/ 3 + c * 3 + s * 2 + s ~/ 3) % 10];
        final runtime = film['minutes'] as int;
        var minute = 10 * 60 + 30 + (s * 35 + c * 10) % 90;
        while (minute <= 22 * 60 + 45) {
          final start = DateTime(
            now.year,
            now.month,
            now.day + offset,
            0,
            minute,
          );
          result.add({
            'id': '${entry.key}-${s + 1}-${Fmt.pattern('yyMMdd-HHmm', start)}',
            'movieId': film['id'],
            'cinemaId': entry.key,
            'screen': s + 1,
            'format': format,
            'startsAt': start.toIso8601String(),
          });
          minute += ((runtime + 25) / 5).ceil() * 5;
        }
      }
    }
  }
  return result;
}();

Json _snack(
  String id,
  String name,
  String detail,
  String category,
  int cents,
) => {
  'id': id,
  'name': name,
  'detail': detail,
  'category': category,
  'cents': cents,
};

final List<Json> seedSnacks = [
  _snack('p1', 'Date night combo', 'Large popcorn, two sodas', 'Combos', 1450),
  _snack('p2', 'Solo combo', 'Medium popcorn, one soda', 'Combos', 950),
  _snack('p3', 'Butter popcorn', 'Large tub', 'Popcorn', 750),
  _snack('p4', 'Caramel popcorn', 'Medium tub', 'Popcorn', 650),
  _snack('p5', 'Loaded nachos', 'Cheese and jalapeno', 'Hot food', 800),
  _snack('p6', 'Bratwurst roll', 'Mustard and onions', 'Hot food', 775),
  _snack('p7', 'Fountain soda', '700 ml', 'Drinks', 450),
  _snack('p8', 'Still water', '500 ml', 'Drinks', 300),
  _snack('p9', 'Sour candy mix', '200 g bag', 'Sweets', 500),
  _snack('p10', 'Chocolate buttons', '150 g bag', 'Sweets', 475),
];
