import 'package:starchart/core/core.dart';

Json _site(
  String id,
  String name,
  double latitude,
  double longitude,
  int offset,
  int darkness,
) => {
  'id': id,
  'name': name,
  'latitude': latitude,
  'longitude': longitude,
  'utcOffsetMinutes': offset,
  'darkness': darkness,
};

final seedSites = [
  _site('lisbon', 'Lisbon', 38.72, -9.14, 0, 8),
  _site('alentejo', 'Alentejo cabin', 38.42, -7.45, 0, 3),
  _site('atacama', 'San Pedro de Atacama', -22.91, -68.20, -240, 1),
  _site('dhaka', 'Dhaka', 23.81, 90.41, 360, 9),
  _site('tromso', 'Tromso', 69.65, 18.96, 60, 4),
];

Json _seen(
  String targetId,
  int daysAgo,
  int hour,
  String site,
  String instrument,
  int rating,
  String notes,
) {
  final now = DateTime.now();
  return {
    'id': 'o_${targetId}_$daysAgo',
    'targetId': targetId,
    'at': DateTime(
      now.year,
      now.month,
      now.day - daysAgo,
      hour,
      20,
    ).toIso8601String(),
    'siteName': site,
    'instrument': instrument,
    'rating': rating,
    'notes': notes,
  };
}

final seedObservations = [
  _seen(
    'planet:saturn',
    2,
    20,
    'Lisbon',
    'telescope',
    5,
    'Rings thin but clearly split from the disc at 80x. Titan off to the west.',
  ),
  _seen(
    'moon:moon',
    4,
    21,
    'Lisbon',
    'binoculars',
    4,
    'Long shadows along the terminator, central peak lit in one crater.',
  ),
  _seen(
    'constellation:orion',
    6,
    23,
    'Alentejo cabin',
    'eyes',
    5,
    'Whole figure standing over the oak. Counted nine stars inside the frame.',
  ),
  _seen(
    'deep:m42',
    6,
    23,
    'Alentejo cabin',
    'telescope',
    5,
    'All four Trapezium stars. The cloud has a greenish tint at low power.',
  ),
  _seen(
    'deep:m45',
    6,
    22,
    'Alentejo cabin',
    'eyes',
    4,
    'Seven without help, a new record.',
  ),
  _seen(
    'deep:m31',
    13,
    21,
    'Alentejo cabin',
    'binoculars',
    4,
    'Fills half the field. Companion M32 just visible.',
  ),
  _seen('constellation:cassiopeia', 13, 21, 'Alentejo cabin', 'eyes', 4, ''),
  _seen(
    'planet:jupiter',
    19,
    5,
    'Lisbon',
    'binoculars',
    3,
    'Two moons on one side, windy.',
  ),
  _seen(
    'star:Albireo',
    47,
    20,
    'Lisbon',
    'telescope',
    5,
    'Gold and blue, like two different lamps.',
  ),
  _seen('deep:m13', 75, 22, 'Alentejo cabin', 'telescope', 4, 'Grainy edges.'),
  _seen(
    'deep:m57',
    75,
    23,
    'Alentejo cabin',
    'telescope',
    3,
    'Tiny grey ring, better when looking slightly to the side.',
  ),
  _seen('constellation:lyra', 110, 22, 'Lisbon', 'eyes', 3, ''),
  _seen('constellation:cygnus', 110, 22, 'Lisbon', 'eyes', 4, ''),
];

List<Json> seedPlan() => [
  for (final id in ['deep:m35', 'planet:jupiter', 'star:Sirius', 'deep:m44'])
    {'id': id, 'addedAt': DateTime.now().toIso8601String()},
];
