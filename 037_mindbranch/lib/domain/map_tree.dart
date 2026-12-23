import 'mind_map.dart';

/// Hierarchy of a map. The first link that points at an idea makes it a branch
/// of the link's origin; ideas without one become additional roots.
class MapTree {
  MapTree(this.map) {
    final origin = <String, String>{};
    final below = <String, List<String>>{};
    for (final link in map.links) {
      if (link.to == map.nodes.firstOrNull?.id) continue;
      if (origin.containsKey(link.to)) continue;
      origin[link.to] = link.from;
      below.putIfAbsent(link.from, () => []).add(link.to);
    }
    // Ideas in a closed loop have an origin but no root, so they come last.
    for (final node in [
      ...map.nodes.where((n) => !origin.containsKey(n.id)),
      ...map.nodes,
    ]) {
      if (depth.containsKey(node.id)) continue;
      roots.add(node.id);
      depth[node.id] = 0;
      final queue = [node.id];
      for (var i = 0; i < queue.length; i++) {
        final id = queue[i];
        for (final next in below[id] ?? const <String>[]) {
          if (depth.containsKey(next)) continue;
          depth[next] = depth[id]! + 1;
          parent[next] = id;
          children.putIfAbsent(id, () => []).add(next);
          queue.add(next);
        }
      }
    }
  }

  final MindMap map;
  final List<String> roots = [];
  final Map<String, int> depth = {};
  final Map<String, String> parent = {};
  final Map<String, List<String>> children = {};

  List<String> childrenOf(String id) => children[id] ?? const [];

  Set<String> descendants(String id) => {
    for (final child in childrenOf(id)) ...{child, ...descendants(child)},
  };

  /// Ideas from the root to [id], inclusive.
  List<MindNode> pathTo(String id) => [
    if (parent[id] case final above?) ...pathTo(above),
    map.node(id)!,
  ];

  /// Depth-first order. Skips branches under collapsed ideas when
  /// [visibleOnly].
  List<MindNode> flatten({bool visibleOnly = false}) {
    final byId = {for (final n in map.nodes) n.id: n};
    final result = <MindNode>[];
    void visit(String id) {
      final node = byId[id]!;
      result.add(node);
      if (visibleOnly && node.collapsed) return;
      childrenOf(id).forEach(visit);
    }

    roots.forEach(visit);
    return result;
  }

  /// Links that are not part of the hierarchy.
  List<MindLink> get crossLinks => [
    for (final l in map.links)
      if (parent[l.to] != l.from && parent[l.from] != l.to) l,
  ];

  bool canMoveUnder(String id, String target) =>
      id != target &&
      !roots.contains(id) &&
      parent[id] != target &&
      !descendants(id).contains(target);
}

/// Restructuring operations used by the outline and the idea page. Each
/// returns the same map when the move is impossible.
extension MapStructure on MindMap {
  /// Moves [id] under [target], after the sibling [after] when given.
  MindMap moveUnder(String id, String target, {String? after}) {
    final tree = MapTree(this);
    if (!tree.canMoveUnder(id, target)) return this;
    final kept = links
        .where(
          (l) =>
              !(l.to == id && l.from == tree.parent[id]) &&
              !(l.from == id && l.to == tree.parent[id]),
        )
        .toList();
    final index = after == null
        ? -1
        : kept.indexWhere((l) => l.from == target && l.to == after);
    kept.insert(index < 0 ? kept.length : index + 1, (from: target, to: id));
    // The new parent must stay the first link pointing at the idea.
    bool isReference(MindLink l) => l.to == id && l.from != target;
    return copyWith(
      links: [
        ...kept.where((l) => !isReference(l)),
        ...kept.where(isReference),
      ],
    );
  }

  /// Makes [id] the last child of the sibling above it.
  MindMap indent(String id) {
    final tree = MapTree(this);
    final siblings = tree.childrenOf(tree.parent[id] ?? '');
    final index = siblings.indexOf(id);
    return index < 1 ? this : moveUnder(id, siblings[index - 1]);
  }

  /// Makes [id] the next sibling of its parent.
  MindMap outdent(String id) {
    final tree = MapTree(this);
    final above = tree.parent[id];
    final target = tree.parent[above ?? ''];
    return target == null ? this : moveUnder(id, target, after: above);
  }

  /// Swaps [id] with the sibling [offset] places away.
  MindMap reorder(String id, int offset) {
    final tree = MapTree(this);
    final above = tree.parent[id];
    if (above == null) return this;
    final siblings = [...tree.childrenOf(above)];
    final from = siblings.indexOf(id);
    final to = from + offset;
    if (to < 0 || to >= siblings.length) return this;
    siblings.insert(to, siblings.removeAt(from));
    bool isBranch(MindLink l) =>
        (l.from == above && siblings.contains(l.to)) ||
        (l.to == above && siblings.contains(l.from));
    return copyWith(
      links: [
        for (final s in siblings) (from: above, to: s),
        ...links.where((l) => !isBranch(l)),
      ],
    );
  }
}
