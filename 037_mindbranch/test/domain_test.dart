import 'package:flutter_test/flutter_test.dart';
import 'package:mindbranch/data/map_repository.dart';
import 'package:mindbranch/domain/edit_history.dart';
import 'package:mindbranch/domain/library.dart';
import 'package:mindbranch/domain/map_layout.dart';
import 'package:mindbranch/domain/map_tree.dart';
import 'package:mindbranch/domain/mind_map.dart';
import 'package:mindbranch/domain/outline.dart';

const _source = '''
Root
  A
    A1
    A2
  B
    > a note
    [ ] B1 (due 2026-05-04)
    [x] B2
  C''';

MindMap _map([MapLayout layout = MapLayout.compact]) =>
    parseOutline(_source, layout: layout, now: DateTime(2026, 5, 4))!;

String _id(MindMap map, String text) =>
    map.nodes.firstWhere((n) => n.text == text).id;

/// Branch texts under [parent].
List<String> _under(MindMap map, String parent) => [
  for (final id in MapTree(map).childrenOf(_id(map, parent)))
    map.node(id)!.text,
];

void main() {
  group('outline', () {
    test('reads levels, tasks, dates and notes', () {
      final map = _map();
      expect(_under(map, 'Root'), ['A', 'B', 'C']);
      expect(map.node(_id(map, 'B'))!.notes, 'a note');
      final task = map.node(_id(map, 'B1'))!;
      expect(task.status, TaskStatus.open);
      expect(task.due, DateTime(2026, 5, 4));
      expect(map.node(_id(map, 'B2'))!.isDone, isTrue);
    });

    test('writing and reading again keeps the structure', () {
      final copy = parseOutline(toOutline(_map()))!;
      expect(toOutline(copy), toOutline(_map()));
    });

    test('reads Markdown headings and rejects blank text', () {
      final map = parseOutline('# Plan\n## One\n### Deep\n## Two')!;
      expect(_under(map, 'Plan'), ['One', 'Two']);
      expect(_under(map, 'One'), ['Deep']);
      expect(parseOutline(' \n\n'), isNull);
    });
  });

  group('structure', () {
    test('an idea cannot move under its own branch', () {
      final map = _map();
      expect(map.moveUnder(_id(map, 'A'), _id(map, 'A1')), map);
    });

    test('indent, outdent and reorder keep siblings in order', () {
      final map = _map();
      final indented = map.indent(_id(map, 'B'));
      expect(_under(indented, 'A'), ['A1', 'A2', 'B']);
      expect(_under(indented.outdent(_id(map, 'B')), 'Root'), ['A', 'B', 'C']);
      expect(_under(map.reorder(_id(map, 'C'), -1), 'Root'), ['A', 'C', 'B']);
      expect(map.reorder(_id(map, 'A'), -1), map);
      expect(map.indent(_id(map, 'A')), map);
    });

    test('deleting a branch deletes everything below, never the root', () {
      final map = _map();
      expect(map.removeBranch(_id(map, 'A')).nodes, hasLength(5));
      expect(map.removeBranch(_id(map, 'Root')), map);
    });

    test('a loose idea joins the idea it is linked to', () {
      final map = _map();
      final a = _id(map, 'A');
      final loose = map.toggleLink(map.nodes.first.id, a);
      expect(MapTree(loose).roots, contains(a));
      final joined = loose.toggleLink(a, _id(map, 'C'));
      expect(_under(joined, 'C'), ['A']);
    });

    test('moving wins over an older reference to the same idea', () {
      final map = _map();
      final b2 = _id(map, 'B2');
      final moved = map
          .toggleLink(_id(map, 'A'), b2)
          .moveUnder(b2, _id(map, 'C'));
      expect(_under(moved, 'C'), ['B2']);
      expect(MapTree(moved).crossLinks, hasLength(1));
    });

    test('extra links are cross-references, not branches', () {
      final map = _map();
      final linked = map.toggleLink(_id(map, 'A'), _id(map, 'B2'));
      final tree = MapTree(linked);
      expect(tree.crossLinks, hasLength(1));
      expect(tree.parent[_id(map, 'B2')], _id(map, 'B'));
    });
  });

  for (final layout in MapLayout.values) {
    test('${layout.name} layout never overlaps ideas', () {
      final map = _map(layout);
      final rects = [
        for (final (i, n) in map.nodes.indexed) nodeRect(n, isRoot: i == 0),
      ];
      for (var i = 0; i < rects.length; i++) {
        for (var j = i + 1; j < rects.length; j++) {
          expect(rects[i].overlaps(rects[j]), isFalse, reason: '$i and $j');
        }
      }
    });
  }

  test('new ideas are placed on free space', () {
    var map = _map();
    for (var i = 0; i < 4; i++) {
      final node = placeUnder(
        map,
        _id(map, 'A'),
        MindNode(id: 'n$i', text: 'New $i', x: 0, y: 0, color: 0),
      );
      for (final (j, other) in map.nodes.indexed) {
        expect(
          nodeRect(node).overlaps(nodeRect(other, isRoot: j == 0)),
          isFalse,
        );
      }
      map = map.addNode(node, parentId: _id(map, 'A'));
    }
  });

  test('history undoes, redoes and forgets redo after a new edit', () {
    final a = _map();
    final b = a.copyWith(title: 'b');
    final history = const EditHistory().record(a);
    final (undone, back) = history.undo(b);
    expect(undone, a);
    expect(back.canRedo, isTrue);
    expect(back.redo(a).$1, b);
    expect(back.record(a).canRedo, isFalse);
  });

  test('history keeps a limited number of steps', () {
    var history = const EditHistory();
    for (var i = 0; i < EditHistory.limit + 5; i++) {
      history = history.record(_map());
    }
    expect(history.past, hasLength(EditHistory.limit));
  });

  test('tasks are grouped by due day and skip deleted maps', () {
    final map = _map();
    final groups = groupTasks([
      map,
      map.copyWith(deletedAt: () => DateTime(2026)),
    ], DateTime(2026, 5, 4, 23));
    expect(groups[TaskBucket.today]!.single.node.text, 'B1');
    expect(groups[TaskBucket.done], hasLength(1));
    expect(
      groupTasks([map], DateTime(2026, 5, 5))[TaskBucket.overdue],
      hasLength(1),
    );
  });

  test('duplicates share no ids with the original', () {
    final map = _map();
    final copy = duplicateMap(map, now: DateTime(2026, 6));
    final ids = {for (final n in map.nodes) n.id};
    expect(copy.nodes.any((n) => ids.contains(n.id)), isFalse);
    expect(toOutline(copy), toOutline(map));
  });

  test('favourites come first and deleted maps are hidden', () {
    final maps = [
      _map().copyWith(title: 'b'),
      _map().copyWith(title: 'z', favourite: true),
      _map().copyWith(title: 'a'),
      _map().copyWith(title: 'c', deletedAt: DateTime.now),
    ];
    expect(browseMaps(maps, sort: MapSort.title).map((m) => m.title), [
      'z',
      'a',
      'b',
    ]);
  });

  test('retention counts whole days', () {
    final map = _map().copyWith(deletedAt: () => DateTime(2026, 5, 1, 23));
    expect(daysUntilErased(map, DateTime(2026, 5, 2, 1), 7), 6);
    expect(daysUntilErased(map, DateTime(2026, 6), 7), 0);
  });

  test('maps survive the JSON mapping', () {
    final map = _map(
      MapLayout.balanced,
    ).copyWith(folderId: 'f', favourite: true);
    expect(mapFromJson(mapToJson(map)), map);
  });
}
