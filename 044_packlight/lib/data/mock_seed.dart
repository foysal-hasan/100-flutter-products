import 'package:packlight/core/core.dart';

import '../domain/generator.dart';
import '../domain/trip.dart';
import 'mappers.dart';
import 'seed_gear.dart';

final MockSeed mockSeed = {
  'trips': _trips,
  'gear': seedGear,
  'templates': seedTemplates,
};

DateTime _day(int offset) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + offset);
}

const _cabin = Luggage(
  id: 'cabin',
  name: 'Green roller',
  kind: LuggageKind.carryOn,
  limitGrams: 8000,
  tareGrams: 2300,
);
const _personal = Luggage(
  id: 'personal',
  name: 'Canvas tote',
  kind: LuggageKind.personal,
  limitGrams: 5000,
  tareGrams: 500,
);
const _hold = Luggage(
  id: 'hold',
  name: 'Big duffel',
  kind: LuggageKind.checked,
  limitGrams: 23000,
  tareGrams: 1700,
);
const _strictCabin = Luggage(
  id: 'cabin',
  name: 'Green roller',
  kind: LuggageKind.carryOn,
  limitGrams: 7000,
  tareGrams: 2300,
);

const _tasks = [
  ('Check in online', 1),
  ('Water the plants', 1),
  ('Empty the fridge', 2),
  ('Hold the mail', 3),
  ('Buy travel insurance', 10),
];

final List<Json> _trips = [
  _trip(
    't1',
    'Island week',
    'Beach',
    5,
    6,
    23,
    30,
    const [_strictCabin, _personal],
    packed: 11,
    worn: const {'Sunglasses'},
    tasksDone: 2,
  ),
  _trip(
    't2',
    'Client summit',
    'Business',
    16,
    3,
    9,
    17,
    const [_cabin, _personal],
    packed: 3,
    worn: const {'Leather shoes'},
    activities: const {'Dinner out'},
  ),
  _trip(
    't3',
    'Ridge trail',
    'Hiking',
    38,
    5,
    4,
    16,
    const [_personal, _hold],
    worn: const {'Trail boots'},
  ),
  _trip(
    't4',
    'Alpine new year',
    'Winter',
    54,
    7,
    -8,
    2,
    const [_cabin, _hold],
    worn: const {'Snow boots', 'Down jacket'},
  ),
  _past(
    'p1',
    'Harbour weekend',
    'City break',
    -9,
    3,
    11,
    19,
    const [_cabin],
    unused: const {'Fleece', 'Day bag'},
    isReviewed: false,
  ),
  _past(
    'p2',
    'Coast and dunes',
    'Beach',
    -58,
    7,
    20,
    28,
    const [_cabin, _personal],
    unused: const {'Quick-dry towel', 'Medication'},
    measured: 9450,
  ),
  _past(
    'p3',
    'Trade fair',
    'Business',
    -104,
    4,
    6,
    14,
    const [_cabin, _personal],
    unused: const {'Fleece', 'Sleepwear', 'Medication'},
    measured: 8900,
  ),
  _past(
    'p4',
    'Hut to hut',
    'Hiking',
    -168,
    6,
    2,
    15,
    const [_personal, _hold],
    unused: const {'Sports kit', 'Medication', 'Fleece'},
    measured: 1950,
  ),
  _past(
    'p5',
    'Old town and coffee',
    'City break',
    -231,
    4,
    8,
    17,
    const [_cabin],
    unused: const {'Fleece', 'Medication', 'Long sleeves'},
    measured: 8100,
  ),
  _past(
    'p6',
    'Snow with friends',
    'Winter',
    -322,
    5,
    -6,
    3,
    const [_cabin, _hold],
    unused: const {'Goggles', 'Fleece', 'Medication'},
    measured: 5200,
  ),
];

Json _trip(
  String id,
  String name,
  String type,
  int inDays,
  int nights,
  int low,
  int high,
  List<Luggage> luggage, {
  int packed = 0,
  int tasksDone = 0,
  Set<String> worn = const {},
  Set<String> activities = const {},
}) {
  final items = generateItems(
    TripPlan(
      type: type,
      nights: nights,
      low: low,
      high: high,
      activities: activities,
    ),
    luggage: luggage,
  );
  return tripToJson(
    Trip(
      id: id,
      name: name,
      type: type,
      departs: _day(inDays),
      nights: nights,
      low: low,
      high: high,
      luggage: luggage,
      items: [
        for (final (i, item) in items.indexed)
          item.copyWith(
            id: '$id-$i',
            isPacked: i < packed && !item.isLastMinute,
            isWorn: worn.contains(item.name),
          ),
      ],
      tasks: [
        for (final (i, (title, before)) in _tasks.reversed.indexed)
          PrepTask(
            id: '$id-task$i',
            title: title,
            daysBefore: before,
            isDone: i < tasksDone,
          ),
      ],
    ),
  );
}

Json _past(
  String id,
  String name,
  String type,
  int inDays,
  int nights,
  int low,
  int high,
  List<Luggage> luggage, {
  required Set<String> unused,
  bool isReviewed = true,
  int? measured,
}) {
  final json = _trip(
    id,
    name,
    type,
    inDays,
    nights,
    low,
    high,
    [luggage.first.copyWith(measuredGrams: measured), ...luggage.skip(1)],
    packed: 99,
    tasksDone: 9,
  );
  final trip = tripFromJson(json);
  final used = {
    for (final i in trip.items)
      if (!unused.contains(i.name)) i.id,
  };
  final packed = trip.copyWith(
    items: [for (final i in trip.items) i.copyWith(isPacked: true)],
  );
  return tripToJson(isReviewed ? packed.reviewed(used) : packed);
}
