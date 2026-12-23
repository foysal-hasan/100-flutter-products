import 'package:railmate/core/core.dart';

import '../domain/network.dart';
import 'mappers.dart';

// Tabular seed data reads better one record per line.
// dart format off
/// (id, name, x, y, label side, facilities)
const _stations = <(String, String, double, double, String, List<String>)>[
  ('northgate', 'Northgate', 2.0, 0.6, 'right', ['Lifts', 'Lounge', 'Bike parking', 'Cafe']),
  ('millbrook', 'Millbrook', 2.0, 2.0, 'left', ['Bike parking']),
  ('ashford', 'Ashford Vale', 3.2, 3.2, 'left', ['Lifts', 'Cafe']),
  ('kingsmere', 'Kingsmere', 4.7, 4.7, 'belowLeft', ['Lifts', 'Lounge', 'Cafe', 'Left luggage', 'Shops']),
  ('harbour', 'Harbour Cross', 6.2, 6.2, 'belowLeft', ['Lifts', 'Cafe', 'Left luggage']),
  ('southport', 'Southport Bay', 6.2, 8.4, 'right', ['Bike parking', 'Beach shuttle']),
  ('westfell', 'Westfell', 0.6, 4.7, 'below', ['Bike parking']),
  ('larkhill', 'Larkhill', 2.0, 4.7, 'above', []),
  ('eastwick', 'Eastwick', 7.4, 4.7, 'right', ['Lifts', 'Cafe']),
  ('fenmoor', 'Fenmoor', 9.2, 3.0, 'above', ['Bike parking']),
  ('thornbury', 'Thornbury', 5.4, 2.4, 'above', ['Cafe']),
  ('docklands', 'Docklands', 7.8, 6.9, 'below', ['Lifts', 'Shops']),
  ('skyport', 'Skyport', 9.3, 6.9, 'above', ['Lifts', 'Cafe', 'Left luggage']),
];

/// (id, name, colour, stations, first departure, every, last, train names)
const _lines = <(String, String, int, List<String>, int, int, int, List<String>)>[
  ('coast', 'Coast Main Line', 0xFFB91C1C, ['northgate', 'millbrook', 'ashford', 'kingsmere', 'harbour', 'southport'], 315, 60, 1395, ['Red Arrow', 'Coastliner', 'Night Heron']),
  ('valley', 'Valley Line', 0xFF1D6FB8, ['westfell', 'larkhill', 'kingsmere', 'eastwick', 'fenmoor'], 340, 60, 1360, ['Valley Express', 'Silver Fern']),
  ('orchard', 'Orchard Line', 0xFF2E8B57, ['ashford', 'thornbury', 'eastwick', 'harbour'], 350, 60, 1370, ['Orchard Runner', 'Green Finch']),
  ('airport', 'Airport Link', 0xFFD98A12, ['kingsmere', 'harbour', 'docklands', 'skyport'], 300, 30, 1410, ['Skyport Shuttle']),
];
// dart format on

final List<Json> seedStations = [
  for (final (id, name, x, y, label, facilities) in _stations)
    {
      'id': id,
      'name': name,
      'x': x,
      'y': y,
      'label': label,
      'facilities': facilities,
    },
];

final List<Json> seedLines = [
  for (final (id, name, color, stations, _, _, _, _) in _lines)
    {'id': id, 'name': name, 'color': color, 'stationIds': stations},
];

final List<Train> seedTrains = [
  for (final (l, (id, _, _, ids, first, every, last, names)) in _lines.indexed)
    for (final (d, stops) in [ids, ids.reversed.toList()].indexed)
      for (final (n, start) in [
        for (var m = first + d * 15; m <= last; m += every) m,
      ].indexed)
        Train(
          id: 'RM${(l + 1) * 1000 + d * 500 + n * 3 + 1}',
          name: names[n % names.length],
          lineId: id,
          // Extra services in the early morning run on working days.
          weekdaysOnly: start < 345,
          stops: _timed(stops, start, l * 2 + d),
        ),
];

List<Stop> _timed(List<String> ids, int start, int track) {
  final places = {for (final j in seedStations) j['id']: stationFromJson(j)};
  var minutes = start;
  return [
    for (final (i, id) in ids.indexed)
      Stop(
        id,
        // 80 km/h between stops plus two minutes at the platform.
        i == 0
            ? minutes
            : minutes +=
                  (places[ids[i - 1]]!.distanceTo(places[id]!) * 0.75).round() +
                  2,
        platform: 1 + (track + id.length) % 6,
      ),
  ];
}
