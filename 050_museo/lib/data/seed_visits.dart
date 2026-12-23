import 'package:museo/core/core.dart';

import '../domain/visit.dart';

final seedNow = DateTime.now();

DateTime seedDay(int offset, [int hour = 0, int minute = 0]) =>
    DateTime(seedNow.year, seedNow.month, seedNow.day + offset, hour, minute);

/// The first open day at least [offset] days away.
DateTime openDay(int offset, int hour, [int minute = 0]) {
  final day = seedDay(offset, hour, minute);
  return Hours.isClosed(day) ? seedDay(offset + 1, hour, minute) : day;
}

Json _event(
  String id,
  String title,
  String kind,
  String host,
  String place,
  DateTime start,
  int minutes,
  int capacity,
  int booked,
  String about, {
  bool going = false,
}) => {
  'id': id,
  'title': title,
  'kind': kind,
  'host': host,
  'place': place,
  'start': start.toIso8601String(),
  'minutes': minutes,
  'capacity': capacity,
  'booked': booked,
  'about': about,
  'going': going,
};

Json _ticket(
  String id,
  String code,
  DateTime at,
  Party party, {
  String show = '',
}) => {
  'id': id,
  'code': code,
  'at': at.toIso8601String(),
  'adults': party.adults,
  'concessions': party.concessions,
  'children': party.children,
  'paidCents': party.total(withShow: show.isNotEmpty),
  'exhibitionId': show,
  'cancelled': false,
};

final List<Json> eventSeed = [
  _event(
    'v1',
    'Drawing with the lights low',
    'Workshop',
    'Ada Sorensen',
    'Room 6',
    openDay(2, 15),
    90,
    16,
    11,
    'Bring nothing. We hand out charcoal, dim the lights and draw what is left. No experience needed.',
    going: true,
  ),
  _event(
    'v2',
    'Curator walk: Salt and Indigo',
    'Talk',
    'Leila Amrani',
    'Room 3',
    openDay(5, 11),
    45,
    20,
    20,
    'The last walk before the show closes, with a look at the back of Tide Cloth.',
  ),
  _event(
    'v3',
    'How to sew an engine',
    'Talk',
    'Yuna Seo',
    'Reading room',
    openDay(8, 14),
    60,
    60,
    37,
    'The artist talks about memory, shipyards and the mistake her father found.',
  ),
  _event(
    'v4',
    'Turning the Governor',
    'Behind the scenes',
    'Conservation team',
    'Room 2',
    openDay(9, 10),
    20,
    8,
    5,
    'Join our conservators for the quarter turn that starts every museum day.',
  ),
  _event(
    'v5',
    'Family hour: Build a balance',
    'Family',
    'Learning team',
    'Room 6',
    openDay(12, 11),
    75,
    24,
    9,
    'Make a mobile that answers in eleven seconds. For ages five and up with an adult.',
  ),
  _event(
    'v6',
    'Reading group: Empty rooms',
    'Reading',
    'Dr Oona Falk',
    'Reading room',
    openDay(15, 15),
    90,
    14,
    6,
    'Three short texts about houses, one painting, and tea.',
  ),
];

final List<Json> slotSeed = [
  for (var d = 0; d < 21; d++)
    for (final (i, slot) in Hours.slots(seedDay(d)).indexed)
      {
        'id': 's$d-$i',
        'at': slot.toIso8601String(),
        'sold': i >= 2 && i <= 4 && d % 6 == 5
            ? 40
            : (11 + d * 7 + i * i * 5 + i * 13) % 41,
      },
];

final List<Json> ticketSeed = [
  _ticket(
    'k1',
    'MU-4K82',
    openDay(2, 13, 30),
    const Party(adults: 2, children: 1),
    show: 'e3',
  ),
  _ticket('k2', 'MU-19TR', openDay(-34, 11), const Party(adults: 1)),
  _ticket(
    'k3',
    'MU-77QD',
    openDay(-128, 14, 30),
    const Party(adults: 1, concessions: 1),
  ),
];
