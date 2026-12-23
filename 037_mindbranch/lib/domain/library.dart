import 'package:mindbranch/core/core.dart' show DateOnly, Entity, newId;

import 'map_tree.dart';
import 'mind_map.dart';

class MapFolder extends Entity {
  const MapFolder({required this.id, required this.name, required this.color});

  @override
  final String id;
  final String name;
  final int color;

  @override
  List<Object?> get props => [id, name, color];
}

/// Saved copy of a map at one moment.
class MapVersion extends Entity {
  const MapVersion({
    required this.id,
    required this.label,
    required this.savedAt,
    required this.map,
  });

  @override
  final String id;
  final String label;
  final DateTime savedAt;
  final MindMap map;

  @override
  List<Object?> get props => [id, label, savedAt, map];
}

/// Reusable outline.
class MapTemplate extends Entity {
  const MapTemplate({
    required this.id,
    required this.title,
    required this.outline,
  });

  @override
  final String id;
  final String title;
  final String outline;

  @override
  List<Object?> get props => [id, title, outline];
}

enum MapSort {
  recent('Last edited'),
  title('Title'),
  size('Most ideas');

  const MapSort(this.label);

  final String label;
}

/// Maps outside the trash, favourites first, then by [sort].
List<MindMap> browseMaps(
  List<MindMap> maps, {
  String? folderId,
  String query = '',
  MapSort sort = MapSort.recent,
}) {
  final text = query.trim().toLowerCase();
  return maps
      .where((m) => !m.isDeleted)
      .where((m) => folderId == null || m.folderId == folderId)
      .where((m) => m.title.toLowerCase().contains(text))
      .toList()
    ..sort((a, b) {
      if (a.favourite != b.favourite) return a.favourite ? -1 : 1;
      return switch (sort) {
        MapSort.recent => b.updatedAt.compareTo(a.updatedAt),
        MapSort.title => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        MapSort.size => b.nodes.length.compareTo(a.nodes.length),
      };
    });
}

/// Independent copy with new ids, so edits never reach the original.
MindMap duplicateMap(MindMap map, {required DateTime now}) {
  final ids = {for (final n in map.nodes) n.id: newId()};
  return map.copyWith(
    id: newId(),
    title: '${map.title} copy',
    nodes: [for (final n in map.nodes) n.copyWith(id: ids[n.id])],
    links: [
      for (final l in map.links)
        if (ids[l.from] != null && ids[l.to] != null)
          (from: ids[l.from]!, to: ids[l.to]!),
    ],
    createdAt: now,
    updatedAt: now,
    favourite: false,
  );
}

/// Whole days before a deleted map is erased. Never negative.
int daysUntilErased(MindMap map, DateTime now, int keepDays) {
  final passed = now.dateOnly.difference(map.deletedAt!.dateOnly).inHours / 24;
  return (keepDays - passed.round()).clamp(0, keepDays);
}

enum TaskBucket {
  overdue('Overdue'),
  today('Today'),
  upcoming('Upcoming'),
  someday('No date'),
  done('Done');

  const TaskBucket(this.label);

  final String label;
}

/// A task idea with the map it belongs to.
typedef MapTask = ({MindMap map, MindNode node});

TaskBucket bucketOf(MindNode task, DateTime now) {
  if (task.isDone) return TaskBucket.done;
  final due = task.due?.dateOnly;
  if (due == null) return TaskBucket.someday;
  if (due.isBefore(now.dateOnly)) return TaskBucket.overdue;
  return due == now.dateOnly ? TaskBucket.today : TaskBucket.upcoming;
}

/// Tasks of all live maps grouped by urgency, earliest due first.
Map<TaskBucket, List<MapTask>> groupTasks(List<MindMap> maps, DateTime now) {
  final groups = {for (final b in TaskBucket.values) b: <MapTask>[]};
  for (final map in maps.where((m) => !m.isDeleted)) {
    for (final node in map.nodes.where((n) => n.isTask)) {
      groups[bucketOf(node, now)]!.add((map: map, node: node));
    }
  }
  for (final group in groups.values) {
    group.sort(
      (a, b) => (a.node.due ?? DateTime(9999)).compareTo(
        b.node.due ?? DateTime(9999),
      ),
    );
  }
  return groups;
}

/// Figures shown on the map's info page.
class MapStats {
  MapStats(MindMap map)
    : tree = MapTree(map),
      ideas = map.nodes.length,
      words = [
        for (final n in map.nodes)
          ...'${n.text} ${n.notes}'.split(RegExp(r'\s+')),
      ].where((w) => w.isNotEmpty).length,
      tasks = map.nodes.where((n) => n.isTask).length,
      done = map.nodes.where((n) => n.isDone).length;

  final MapTree tree;
  final int ideas;
  final int words;
  final int tasks;
  final int done;

  int get levels =>
      tree.depth.values.fold(0, (deepest, d) => d > deepest ? d : deepest) + 1;

  double get progress => tasks == 0 ? 0 : done / tasks;

  /// Ideas in each main branch, including the branch itself.
  List<(MindNode, int)> get branches => [
    for (final id in tree.childrenOf(tree.roots.first))
      (tree.map.node(id)!, tree.descendants(id).length + 1),
  ]..sort((a, b) => b.$2.compareTo(a.$2));
}
