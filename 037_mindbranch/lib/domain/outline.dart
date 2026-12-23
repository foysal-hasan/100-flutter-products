import 'package:mindbranch/core/core.dart' show newId;

import 'map_layout.dart';
import 'map_tree.dart';
import 'mind_map.dart';

final _task = RegExp(r'^\[([ xX])\]\s*');
final _due = RegExp(r'\s*\(due (\d{4}-\d{2}-\d{2})\)\s*$');
final _bullet = RegExp(r'^(?:[-*+•]|\d+[.)]|#+)\s+');

/// Reads an indented list into a map. The first line is the central idea.
/// `[ ]` and `[x]` mark tasks, `(due 2027-01-31)` sets a date and a line that
/// starts with `>` adds a note to the idea above. Null when there is no text.
MindMap? parseOutline(
  String source, {
  MapLayout layout = MapLayout.compact,
  DateTime? now,
}) {
  final nodes = <MindNode>[];
  final links = <MindLink>[];

  /// Indentation and node id of the current ancestors.
  final stack = <(int, String)>[];
  var branch = 0;
  for (final raw in source.replaceAll('\t', '    ').split('\n')) {
    var text = raw.trim();
    if (text.isEmpty) continue;
    if (text.startsWith('>') && nodes.isNotEmpty) {
      final note = text.substring(1).trim();
      final last = nodes.last;
      nodes.last = last.copyWith(
        notes: last.notes.isEmpty ? note : '${last.notes}\n$note',
      );
      continue;
    }
    final heading = RegExp('^#+').firstMatch(text)?.group(0)?.length;
    final indent = heading ?? raw.length - raw.trimLeft().length + 100;
    text = text.replaceFirst(_bullet, '');
    var status = TaskStatus.none;
    if (_task.firstMatch(text) case final m?) {
      status = m[1] == ' ' ? TaskStatus.open : TaskStatus.done;
      text = text.substring(m.end);
    }
    DateTime? due;
    if (_due.firstMatch(text) case final m?) {
      due = DateTime.tryParse(m[1]!);
      text = text.substring(0, m.start);
    }
    if (text.isEmpty) continue;
    while (stack.length > 1 && stack.last.$1 >= indent) {
      stack.removeLast();
    }
    final parent = stack.lastOrNull?.$2;
    final color = switch (stack.length) {
      0 => nodePalette.first,
      1 => nodePalette[1 + branch++ % (nodePalette.length - 1)],
      _ => nodes.firstWhere((n) => n.id == parent).color,
    };
    final node = MindNode(
      id: newId(),
      text: text,
      x: 0,
      y: 0,
      color: color,
      status: due != null && status == TaskStatus.none
          ? TaskStatus.open
          : status,
      due: due,
    );
    nodes.add(node);
    if (parent != null) links.add((from: parent, to: node.id));
    stack.add((indent, node.id));
  }
  if (nodes.isEmpty) return null;
  final time = now ?? DateTime.now();
  return arrange(
    MindMap(
      id: newId(),
      title: nodes.first.text,
      nodes: nodes,
      links: links,
      layout: layout,
      createdAt: time,
      updatedAt: time,
    ),
  );
}

/// Writes [map] in the format [parseOutline] reads.
String toOutline(MindMap map) {
  final tree = MapTree(map);
  String line(MindNode n) {
    final indent = '  ' * tree.depth[n.id]!;
    final task = switch (n.status) {
      TaskStatus.none => '',
      TaskStatus.open => '[ ] ',
      TaskStatus.done => '[x] ',
    };
    final due = n.due == null
        ? ''
        : ' (due ${n.due!.toIso8601String().substring(0, 10)})';
    final notes = n.notes.isEmpty
        ? ''
        : '\n${n.notes.split('\n').map((l) => '$indent  > $l').join('\n')}';
    return '$indent- $task${n.text}$due$notes';
  }

  return tree.flatten().map(line).join('\n');
}
