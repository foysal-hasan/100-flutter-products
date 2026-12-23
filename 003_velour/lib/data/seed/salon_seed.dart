import 'package:velour/core/core.dart';

import 'client_seed.dart';

final List<Json> stylistSeed = [
  {
    'id': 'st1',
    'name': 'Inès Laurier',
    'speciality': 'Evening and occasion',
    'bio':
        'Fifteen years in costume for the opera. Believes every gown needs '
        'one flaw, usually the shoes.',
    'languages': 'English, French',
    'worksOn': [2, 3, 4, 5, 6],
    'busyHours': {
      '2': [11, 15],
      '3': [10, 13],
      '4': [14, 16],
      '5': [10, 11, 17],
      '6': [12, 15],
    },
  },
  {
    'id': 'st2',
    'name': 'Theo Brandt',
    'speciality': 'Tailoring and workwear',
    'bio':
        'Trained as a cutter. Will tell you which jacket to alter and which '
        'one to let go.',
    'languages': 'English, German',
    'worksOn': [1, 2, 3, 5],
    'busyHours': {
      '1': [10, 14],
      '2': [12, 16],
      '3': [15],
      '5': [11, 13],
    },
  },
  {
    'id': 'st3',
    'name': 'Marisol Vega',
    'speciality': 'Colour and capsule wardrobes',
    'bio':
        'Packs three weeks into a cabin case. Asks for five pieces and hands '
        'back ten outfits.',
    'languages': 'English, Spanish',
    'worksOn': [1, 3, 4, 6],
    'busyHours': {
      '1': [13],
      '3': [11, 12],
      '4': [10, 15],
      '6': [10, 11, 14],
    },
  },
];

/// Next date at least [after] days away that falls on [weekday].
DateTime _next(int weekday, int after, int hour) {
  var date = day(after);
  while (date.weekday != weekday) {
    date = DateTime(date.year, date.month, date.day + 1);
  }
  return DateTime(date.year, date.month, date.day, hour);
}

final List<Json> appointmentSeed = [
  {
    'id': 'ap1',
    'stylistId': 'st1',
    'service': 'occasion',
    'place': 'salon',
    'startsAt': _next(DateTime.wednesday, 2, 14).toIso8601String(),
    'note': 'Opening night at the opera, floor length.',
    'lookId': 'l2',
    'cancelledAt': null,
  },
  {
    'id': 'ap2',
    'stylistId': 'st2',
    'service': 'fitting',
    'place': 'salon',
    'startsAt': _next(DateTime.monday, -22, 11).toIso8601String(),
    'note': 'Trouser hem for the ankle boot.',
    'lookId': null,
    'cancelledAt': null,
  },
  {
    'id': 'ap3',
    'stylistId': 'st3',
    'service': 'edit',
    'place': 'video',
    'startsAt': _next(DateTime.saturday, -80, 16).toIso8601String(),
    'note': '',
    'lookId': null,
    'cancelledAt': null,
  },
];
