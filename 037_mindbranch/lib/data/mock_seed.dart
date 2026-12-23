import 'package:mindbranch/core/core.dart';

import '../domain/library.dart';
import '../domain/map_layout.dart';
import '../domain/mind_map.dart';
import '../domain/outline.dart';
import 'map_repository.dart';
import 'seed_outlines.dart';

/// Marks applied to seeded ideas by their text.
const _markers = {
  'Guests': Marker.people,
  'Microphone': Marker.money,
  'First episode': Marker.star,
  'Budget': Marker.money,
  'Risks': Marker.risk,
  'Venue': Marker.place,
  'Question': Marker.question,
  'Timeline': Marker.time,
  'Pricing': Marker.money,
  'Themes': Marker.idea,
  'Day in Sintra': Marker.star,
};

MindMap _build(SeedMap seed, int index) {
  final now = DateTime.now();
  final updated = now.subtract(Duration(hours: 3 + index * 19));
  var map = parseOutline(_withDates(seed.outline, now), layout: seed.layout)!;
  if (seed.id == 'podcast') {
    String id(String text) => map.nodes.firstWhere((n) => n.text == text).id;
    map = map.toggleLink(id('Guests'), id('Record'));
  }
  return arrange(
    map.copyWith(
      id: seed.id,
      nodes: [for (final n in map.nodes) n.copyWith(marker: _markers[n.text])],
      folderId: seed.folder,
      favourite: seed.favourite,
      createdAt: updated.subtract(Duration(days: 6 + index * 4)),
      updatedAt: updated,
      deletedAt: () => seed.deletedDaysAgo == null
          ? null
          : now.subtract(Duration(days: seed.deletedDaysAgo!)),
    ),
  );
}

/// Replaces `@+3` with a due date three days from [now].
String _withDates(String outline, DateTime now) =>
    outline.replaceAllMapped(RegExp(r'@([+-]\d+)'), (m) {
      final day = DateTime(now.year, now.month, now.day + int.parse(m[1]!));
      return '(due ${day.toIso8601String().substring(0, 10)})';
    });

final List<MindMap> _maps = [
  for (final (i, seed) in seedMaps.indexed) _build(seed, i),
];

final MockSeed mockSeed = {
  'maps': [
    for (final map in _maps)
      mapToJson(
        map.id == 'strategy'
            ? map.copyWith(
                nodes: [
                  for (final n in map.nodes)
                    n.text == 'Launch podcast'
                        ? n.copyWith(linkedMapId: 'podcast')
                        : n,
                ],
              )
            : map,
      ),
  ],
  'folders': [
    {'id': 'work', 'name': 'Work', 'color': 0xFF2563EB},
    {'id': 'home', 'name': 'Home', 'color': 0xFF059669},
    {'id': 'creative', 'name': 'Creative', 'color': 0xFFE11D48},
  ],
  'versions': [
    for (final (i, label) in const [
      'Before guest changes',
      'First draft',
    ].indexed)
      versionToJson(
        MapVersion(
          id: 'v$i',
          label: label,
          savedAt: DateTime.now().subtract(Duration(days: 1 + i * 4, hours: 2)),
          map: _trimmed(_maps.first, 5 + i * 4),
        ),
      ),
  ],
  'templates': [
    {
      'id': 'weekly',
      'title': 'My weekly review',
      'outline':
          'Weekly review\n  Went well\n  Went badly\n  Learned\n'
          '  Next week\n    [ ] Top priority\n    [ ] Second priority',
    },
  ],
};

/// [map] without its last [count] ideas, as an earlier version.
MindMap _trimmed(MindMap map, int count) {
  final kept = map.nodes.take(map.nodes.length - count).toList();
  final ids = {for (final n in kept) n.id};
  return arrange(
    map.copyWith(
      nodes: kept,
      links: map.links
          .where((l) => ids.contains(l.from) && ids.contains(l.to))
          .toList(),
    ),
  );
}
