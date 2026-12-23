import 'package:inkpad/core/core.dart';

String _hoursAgo(num hours) => DateTime.now()
    .subtract(Duration(minutes: (hours * 60).round()))
    .toIso8601String();

/// A reminder [days] from today at [hour].
Json _remind(int days, int hour, [String repeat = 'never']) {
  final now = DateTime.now();
  return {
    'at': DateTime(now.year, now.month, now.day + days, hour).toIso8601String(),
    'repeat': repeat,
  };
}

int _next = 0;

Json _note(
  String title,
  String body,
  String color, {
  List<String> labels = const [],
  String? notebook,
  bool pinned = false,
  String status = 'active',
  Json? reminder,
  num? editedHoursAgo,
  int? trashedDaysAgo,
  List<(num hoursAgo, String title, String body)> versions = const [],
}) {
  final n = ++_next;
  final edited = editedHoursAgo ?? n * 9;
  return {
    'id': 'n$n',
    'title': title,
    'body': body,
    'color': color,
    'labels': labels,
    'notebookId': notebook,
    'pinned': pinned,
    'status': status,
    'reminder': reminder,
    'createdAt': _hoursAgo(edited + 60 + n * 5),
    'updatedAt': _hoursAgo(edited),
    'trashedAt': trashedDaysAgo == null ? null : _hoursAgo(trashedDaysAgo * 24),
    'versions': [
      for (final (hours, title, body) in versions)
        {'at': _hoursAgo(hours), 'title': title, 'body': body},
    ],
  };
}

const _lisbon =
    'Five days in April, travelling light.\n\n'
    '## Do not miss\n'
    '- Tram 28 *early* in the morning\n'
    '- Pastry shop near the river\n'
    '- Day trip to **Sintra**\n\n'
    '## Before leaving\n'
    '- [x] Book flights\n'
    '- [x] Reserve the flat in Alfama\n'
    '- [ ] Sintra tickets\n'
    '- [ ] Travel insurance\n\n'
    'Packing: see [[Carry-on list]].';

const _talk =
    'Twenty minutes, then questions.\n\n'
    '1. Why small teams ship faster\n'
    '2. The cost of handoffs\n'
    '3. Three habits to copy\n\n'
    '> People remember one story and one number.\n\n'
    'Source material: [[Retro notes]] and [[Book list]].\n\n'
    '- [x] Outline\n'
    '- [ ] First draft of slides\n'
    '- [ ] Rehearse with Maya';

final List<Json> mockNotes = [
  _note(
    'Lisbon in spring',
    _lisbon,
    'sky',
    labels: ['Trips'],
    notebook: 'nb3',
    pinned: true,
    reminder: _remind(2, 18),
    editedHoursAgo: 3,
    versions: [
      (
        52,
        'Lisbon in spring',
        'Five days in April, travelling light.\n\n'
            '## Do not miss\n'
            '- Tram 28 *early* in the morning\n'
            '- Pastry shop near the river\n\n'
            '## Before leaving\n'
            '- [x] Book flights\n'
            '- [ ] Reserve the flat in Alfama',
      ),
      (190, 'Lisbon?', 'Five days in April.\n- Tram 28\n- Book flights'),
    ],
  ),
  _note(
    'Talk outline',
    _talk,
    'butter',
    labels: ['Ideas', 'Speaking'],
    notebook: 'nb1',
    pinned: true,
    reminder: _remind(0, 23),
    editedHoursAgo: 6,
  ),
  _note(
    'Lemon pasta',
    '**Serves** 2, **ready in** 20 min\n\n'
        '- [x] Spaghetti\n- [x] Two lemons\n- [ ] Parmesan\n- [ ] Basil\n\n'
        'Save a cup of pasta water and toss *off* the heat.',
    'peach',
    labels: ['Dinner'],
    notebook: 'nb2',
  ),
  _note(
    'Book list',
    '- The Quiet Harbor\n- Maps of Small Places\n- How Rivers Think\n\n'
        'Next: ask Ines what she is reading.',
    'paper',
    notebook: 'nb4',
  ),
  _note(
    'Plant diary app',
    'A diary that reminds you by looking at the *weather*, not the calendar.\n\n'
        'What would the first screen show?',
    'mint',
    labels: ['Ideas'],
  ),
  _note(
    'Retro notes',
    '## Went well\n- Pairing on the release\n\n'
        '## Improve\n- Write acceptance criteria before estimating\n\n'
        '- [ ] Share with the team',
    'lilac',
    labels: ['Team'],
    notebook: 'nb1',
    reminder: _remind(-1, 9),
  ),
  _note(
    'Gift for Ines',
    'Ceramic mug, linen notebook or the blue scarf from the market.',
    'rose',
    labels: ['Family'],
    reminder: _remind(5, 12),
  ),
  _note(
    'Running plan',
    '- **Mon** easy 5 km\n- **Wed** intervals 6 x 400 m\n- **Sat** long 12 km',
    'mint',
    labels: ['Health'],
    reminder: _remind(1, 7, 'weekly'),
  ),
  _note('', 'Make it simple, then make it kind.', 'butter', notebook: 'nb4'),
  _note(
    'Desk setup',
    'Monitor arm, warm lamp, cable tray.\n\n- [ ] Measure the desk depth first',
    'paper',
  ),
  _note(
    'Sourdough log',
    '## Batch 4\n75% hydration, 5 h bulk at 24 degrees. **Best crumb so far.**\n\n'
        '## Batch 3\n70%, under-proofed.',
    'peach',
    labels: ['Baking'],
    notebook: 'nb2',
  ),
  _note(
    'Carry-on list',
    '- [ ] Passport\n- [ ] Charger and adapter\n- [ ] Rain jacket\n- [ ] Book\n\n'
        'Used for [[Lisbon in spring]].',
    'sky',
    labels: ['Trips'],
    notebook: 'nb3',
  ),
  _note(
    'Sync with design',
    '- Empty states are ready\n- Icons land on Thursday\n\n- [x] Send feedback\n- [ ] Pick the final palette',
    'sky',
    labels: ['Team'],
    notebook: 'nb1',
  ),
  _note(
    'Highlights: How Rivers Think',
    '> A river is never late.\n\nUseful for the opening of [[Talk outline]].',
    'lilac',
    labels: ['Quotes'],
    notebook: 'nb4',
  ),
  _note(
    'Tomato soup',
    'Roast the tomatoes first, 40 min at 200 degrees. Add a spoon of miso.',
    'rose',
    labels: ['Dinner'],
    notebook: 'nb2',
  ),
  _note(
    'Old apartment checklist',
    '- [x] Return keys\n- [x] Read the meters\n- [x] Forward the mail',
    'sky',
    status: 'archived',
    editedHoursAgo: 900,
  ),
  _note(
    'Conference packing',
    'Badge, charger, business cards.',
    'lilac',
    labels: ['Trips'],
    notebook: 'nb3',
    status: 'archived',
    editedHoursAgo: 1100,
  ),
  _note(
    'Draft shopping list',
    'Milk, oats, apples',
    'paper',
    status: 'trashed',
    editedHoursAgo: 100,
    trashedDaysAgo: 3,
  ),
  _note(
    'Name ideas',
    'Lantern, Fieldwork, Slow Post',
    'butter',
    labels: ['Ideas'],
    status: 'trashed',
    editedHoursAgo: 700,
    trashedDaysAgo: 26,
  ),
];
