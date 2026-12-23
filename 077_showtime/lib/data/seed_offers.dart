import 'package:showtime/core/core.dart';

import 'seed_tickets.dart';

final List<Json> seedRewards = [
  {
    'id': 'w1',
    'name': 'Free fountain soda',
    'detail': '700 ml, any flavour',
    'points': 500,
    'kind': 'snack',
    'snackId': 'p7',
  },
  {
    'id': 'w2',
    'name': 'Free butter popcorn',
    'detail': 'Large tub',
    'points': 800,
    'kind': 'snack',
    'snackId': 'p3',
  },
  {
    'id': 'w3',
    'name': 'Free film ticket',
    'detail': 'Any fare and format, premium seats excluded',
    'points': 1600,
    'kind': 'ticket',
    'snackId': null,
  },
  {
    'id': 'w4',
    'name': 'Free date night combo',
    'detail': 'Large popcorn and two sodas',
    'points': 5000,
    'kind': 'snack',
    'snackId': 'p1',
  },
];

final List<Json> seedPromos = [
  {
    'id': 'MOVIE10',
    'detail': '10% off any order',
    'percent': 10,
    'minimumCents': 0,
    'expiresAt': seedDate(-60, 0, 0).toIso8601String(),
  },
  {
    'id': 'FULLHOUSE',
    'detail': r'20% off orders over $60',
    'percent': 20,
    'minimumCents': 6000,
    'expiresAt': seedDate(-30, 0, 0).toIso8601String(),
  },
  {
    'id': 'SUMMER',
    'detail': '25% off summer screenings',
    'percent': 25,
    'minimumCents': 0,
    'expiresAt': seedDate(40, 0, 0).toIso8601String(),
  },
];

final List<Json> seedCards = [
  {
    'id': 'k1',
    'nickname': 'Everyday card',
    'lastFour': '4242',
    'expiryMonth': 9,
    'expiryYear': DateTime.now().year + 2,
    'isDefault': true,
  },
  {
    'id': 'k2',
    'nickname': 'Travel card',
    'lastFour': '1881',
    'expiryMonth': 1,
    'expiryYear': DateTime.now().year - 1,
    'isDefault': false,
  },
];
