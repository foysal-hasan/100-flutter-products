import 'package:showtime/core/core.dart';

import 'seed_movies.dart';
import 'seed_venues.dart';

DateTime seedDate(int daysAgo, int hour, int minute) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - daysAgo, hour, minute);
}

int _minutes(String movieId) =>
    seedMovies.firstWhere((m) => m['id'] == movieId)['minutes'] as int;

Json _visit(
  String id,
  String movie,
  String cinema,
  DateTime startsAt,
  List<String> seats,
  int cents, {
  String format = 'Standard',
  Map<String, int> snacks = const {},
  int spent = 0,
  DateTime? cancelledAt,
}) => {
  'id': id,
  'code':
      'ST-${(id.codeUnits.fold(7919, (a, b) => a * 53 + b) % 1679616).toRadixString(36).toUpperCase().padLeft(5, '4')}',
  'screeningId': 'past-$id',
  'movieId': movie,
  'cinemaId': cinema,
  'screen': 1 + cents % 4,
  'format': format,
  'startsAt': startsAt.toIso8601String(),
  'minutes': _minutes(movie),
  'seats': seats,
  'fares': {'Adult': seats.length},
  'snacks': snacks,
  'totalCents': cents,
  'feeCents': seats.length * 150,
  'pointsEarned': cents ~/ 100 * 10,
  'pointsSpent': spent,
  'cardLabel': 'Everyday card ending 4242',
  'bookedAt': startsAt.subtract(const Duration(days: 2)).toIso8601String(),
  'cancelledAt': cancelledAt?.toIso8601String(),
  'refundCents': cancelledAt == null ? 0 : cents - seats.length * 150,
};

/// Tomorrow evening at the home cinema, taken from the live schedule.
final Json _tomorrow = () {
  final screening = seedScreenings.firstWhere((s) {
    final start = DateTime.parse(s['startsAt'] as String);
    return s['cinemaId'] == 'c1' &&
        s['screen'] == 1 &&
        start.dateOnly == seedDate(-1, 0, 0) &&
        start.hour >= 17;
  });
  return {
    ..._visit(
      't1',
      screening['movieId'] as String,
      'c1',
      DateTime.parse(screening['startsAt'] as String),
      ['F5', 'F6'],
      4600,
      format: 'Giant XL',
      snacks: {'Date night combo': 1},
    ),
    'screeningId': screening['id'],
    'screen': 1,
    'bookedAt': seedDate(1, 19, 4).toIso8601String(),
  };
}();

final List<Json> seedTickets = [
  _tomorrow,
  _visit('t2', 'm5', 'c4', seedDate(4, 21, 15), ['E4', 'E5'], 3100),
  _visit(
    't3',
    'm8',
    'c1',
    seedDate(9, 20, 30),
    ['D4', 'D5'],
    3850,
    snacks: {'Butter popcorn': 1},
  ),
  _visit(
    't4',
    'm2',
    'c2',
    seedDate(16, 18, 40),
    ['C3', 'C4'],
    3800,
    format: 'Recliner',
  ),
  _visit(
    't5',
    'm4',
    'c3',
    seedDate(24, 11, 5),
    ['D5', 'D6', 'D7'],
    4350,
    format: '3D',
  ),
  _visit(
    't6',
    'm6',
    'c2',
    seedDate(19, 20, 0),
    ['B2'],
    1550,
    cancelledAt: seedDate(20, 9, 30),
  ),
  _visit(
    't7',
    'm7',
    'c5',
    seedDate(38, 19, 50),
    ['H5', 'H6'],
    4300,
    format: 'Giant XL',
  ),
  _visit('t8', 'm10', 'c1', seedDate(27, 20, 15), ['E6'], 1550, spent: 500),
  _visit('t9', 'm8', 'c4', seedDate(46, 17, 30), ['D7'], 1550),
  _visit('t10', 'm2', 'c1', seedDate(61, 19, 0), ['F4', 'F5'], 3700),
  _visit('t11', 'm7', 'c1', seedDate(75, 21, 0), ['D5'], 1550),
  _visit(
    't12',
    'm1',
    'c1',
    seedDate(102, 20, 10),
    ['G5', 'G6'],
    4600,
    format: 'Giant XL',
  ),
  _visit(
    't13',
    'm9',
    'c2',
    seedDate(131, 16, 45),
    ['C5'],
    1900,
    format: 'Recliner',
  ),
  _visit('t14', 'm4', 'c3', seedDate(164, 10, 40), ['E3', 'E4'], 2750),
  _visit('t15', 'm3', 'c5', seedDate(199, 22, 10), ['E5'], 1550, spent: 800),
];
