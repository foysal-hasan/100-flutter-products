import 'package:radiogarden/core/core.dart';

/// Station id to its morning, afternoon and night show, with an optional
/// weekend show.
const _line = {
  'r1': ['Blue Mornings', 'Brass Hour', 'After Midnight', 'Weekend Jazz'],
  'r12': ['Backroom Breakfast', 'Slide Lessons', 'Last Call'],
  'r2': ['Warm Circuits', 'Club Transit', 'Low Tide Mix'],
  'r13': ['Mint Tea Hour', 'Caravan', 'Medina After Dark', 'Weekend World'],
  'r3': ['Sabor Vivo', 'La Terraza', 'Noche Lenta'],
  'r14': ['Ferry Rock', 'Surf Report', 'Garage Hour'],
  'r4': ['Slow Snow', 'Fjord Drift', 'Aurora Sessions', 'Weekend Ambient'],
  'r15': ['Chorus Line', 'Subway Singles', 'Neon Encore'],
  'r5': ['Morning Brief', 'City Desk', 'Late Questions'],
  'r16': ['Primer Mate', 'Milonga Drive', 'Corrientes 1 AM', 'Weekend Latin'],
  'r6': ['Chamber Hour', 'The Long Symphony', 'Evening Keys'],
  'r17': ['Sunrise Standards', 'Vinyl Lunch', 'Cloth of Gold'],
  'r7': ['Platform Nine', 'City Lights', 'Last Train Pop', 'Weekend Pop'],
  'r18': ['Coffee Row', 'Field Notes', 'The Night Shift'],
  'r8': ['Porch Songs', 'Highway Set', 'Campfire Tales'],
  'r19': ['Ferry Breakfast', 'Bazaar Radio', 'Golden Horn', 'Weekend World'],
  'r9': ['Sunrise Groove', 'Market Rhythm', 'Island Night'],
  'r20': ['First Light', 'Quartet Room', 'Midnight Sun'],
  'r10': ['Loud Lunch', 'Feedback', 'B-Side Club', 'Weekend Rock'],
  'r21': ['Platform Hits', 'Tiffin Time', 'Marine Drive'],
  'r11': ['Rainy Desk', 'Rooftop Tapes', 'Quiet Traffic'],
  'r22': ['Maresia', 'Hammock Hour', 'Morning Fog', 'Weekend Ambient'],
};

const _hosts = [
  'Rosa Lemos',
  'Dieter Kahn',
  'Marcus Bell',
  'Nadia Haddad',
  'Ingrid Solheim',
  'Paulo Reis',
  'Yuki Mori',
  'Femi Adeyemi',
  'Clara Stein',
  'Hank Dawson',
  'Priya Nair',
  'Sam Whitlow',
  'Lucia Ferro',
  'Omar Said',
  'Jun Park',
  'Elsa Berg',
];

const _descriptions = [
  [
    'A gentle start with new releases and listener dedications.',
    'Wake-up picks, weather and one story worth telling.',
  ],
  [
    'Guests, deep cuts and requests from the inbox.',
    'A themed hour: one mood, twelve tracks, no repeats.',
  ],
  [
    'Long mixes for people who are still awake.',
    'Lights low. The host talks less as the night goes on.',
  ],
  [
    'The best of the week, plus requests.',
    'The best of the week, plus requests.',
  ],
];

const _weekdays = [1, 2, 3, 4, 5];
const _everyDay = [1, 2, 3, 4, 5, 6, 7];

/// Staggers start times from station to station so the guide is never uniform.
final List<Json> seedPrograms = [
  for (final (i, entry) in _line.entries.indexed)
    for (final (slot, title) in entry.value.indexed)
      {
        'id': '${entry.key}-${'abcd'[slot]}',
        'stationId': entry.key,
        'title': title,
        'host': _hosts[(i * 3 + slot) % _hosts.length],
        'description': _descriptions[slot][i % 2],
        'days': switch (slot) {
          0 => _weekdays,
          1 => i.isOdd ? _everyDay : _weekdays,
          2 => _everyDay,
          _ => [6, 7],
        },
        'startMinute':
            60 *
            switch (slot) {
              0 => 6 + i % 3,
              1 => 12 + i % 4,
              2 => 21 + i % 3,
              _ => 9 + i % 2,
            },
        'durationMinutes': switch (slot) {
          0 => i.isOdd ? 180 : 240,
          1 => 120,
          2 => 180,
          _ => 240,
        },
      },
];
