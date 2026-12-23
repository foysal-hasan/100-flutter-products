import 'dart:math' as math;
import 'dart:ui' show Offset, Rect, Size;

import 'map_tree.dart';
import 'mind_map.dart';

enum MapLayout {
  compact('Compact', 'Two columns under the central idea'),
  balanced('Balanced', 'Branches on both sides'),
  rightTree('Tree', 'Everything grows to the right');

  const MapLayout(this.label, this.description);

  final String label;
  final String description;
}

/// Size of an idea on the canvas, estimated from its text so that layout and
/// links do not depend on rendering.
Size nodeSize(MindNode node, {bool isRoot = false}) {
  final extra = (node.marker == Marker.none ? 0 : 22) + (node.isTask ? 24 : 0);
  const maxText = 144.0;
  final perCharacter = isRoot ? 9.6 : 7.8;
  final ideal = node.text.length * perCharacter;
  final width = math.min(ideal, maxText);
  final lines = _lines(node.text, (maxText / perCharacter).floor());
  return Size(
    math.max(width + extra + 34, 76),
    (isRoot ? 30 : 22) + lines * (isRoot ? 23 : 19),
  );
}

/// Greedy word wrap, matching how text breaks inside a bubble.
int _lines(String text, int perLine) {
  var lines = 1;
  var used = 0;
  for (final word in text.split(' ')) {
    if (used > 0 && used + 1 + word.length > perLine) {
      lines++;
      used = word.length;
    } else {
      used += (used > 0 ? 1 : 0) + word.length;
    }
    lines += used ~/ (perLine + 1);
    used = used > perLine ? used % perLine : used;
  }
  return math.min(lines, 4);
}

Rect nodeRect(MindNode node, {bool isRoot = false}) {
  final size = nodeSize(node, isRoot: isRoot);
  return Rect.fromCenter(
    center: Offset(node.x, node.y),
    width: size.width,
    height: size.height,
  );
}

const _columnGap = 54.0;
const _rowGap = 16.0;
const _indent = 26.0;

/// Repositions every idea according to [MindMap.layout]. Collapsed branches
/// keep their relative place so they reopen without overlapping.
MindMap arrange(MindMap map) {
  if (map.nodes.isEmpty) return map;
  final layout = _Arranger(map);
  switch (map.layout) {
    case MapLayout.compact:
      layout.compact();
    case MapLayout.balanced:
      layout.sides(balanced: true);
    case MapLayout.rightTree:
      layout.sides(balanced: false);
  }
  return layout.result();
}

class _Arranger {
  _Arranger(this.map) : tree = MapTree(map) {
    for (final n in map.nodes) {
      sizes[n.id] = nodeSize(n, isRoot: n.id == map.nodes.first.id);
    }
  }

  final MindMap map;
  final MapTree tree;
  final Map<String, Size> sizes = {};
  final Map<String, Offset> at = {};

  static const _centre = canvasSize / 2;

  double _height(String id) => sizes[id]!.height;

  void compact() {
    var top = _centre;
    for (final root in tree.roots) {
      final branches = tree.childrenOf(root);
      at[root] = Offset(_centre, top + _height(root) / 2);
      final start = top + _height(root) + 44;
      final ends = [start, start];
      final left = <String>{};
      for (final branch in branches) {
        final column = ends[0] <= ends[1] ? 0 : 1;
        if (column == 0) left.addAll({branch, ...tree.descendants(branch)});
        ends[column] = _stack(branch, _centre + 20, ends[column]) + 14;
      }
      // Shift the left column so that its widest idea ends at the spine.
      final edge = left.fold(
        0.0,
        (edge, id) => math.max(edge, at[id]!.dx + sizes[id]!.width / 2),
      );
      for (final id in left) {
        at[id] = at[id]!.translate(_centre - 20 - edge, 0);
      }
      top = ends.reduce(math.max) + 40;
    }
  }

  /// Lays out [id] and its branches as an indented list. Returns the bottom.
  double _stack(String id, double left, double top) {
    final size = sizes[id]!;
    at[id] = Offset(left + size.width / 2, top + size.height / 2);
    var bottom = top + size.height + 12;
    for (final child in tree.childrenOf(id)) {
      bottom = _stack(child, left + _indent, bottom);
    }
    return bottom;
  }

  void sides({required bool balanced}) {
    var middle = _centre;
    for (final root in tree.roots) {
      final right = <String>[];
      final left = <String>[];
      var rightHeight = 0.0;
      var leftHeight = 0.0;
      for (final branch in tree.childrenOf(root)) {
        final height = _span(branch) + _rowGap;
        if (!balanced || rightHeight <= leftHeight) {
          right.add(branch);
          rightHeight += height;
        } else {
          left.add(branch);
          leftHeight += height;
        }
      }
      final tallest = [rightHeight, leftHeight, _height(root)].reduce(math.max);
      if (root != tree.roots.first) middle += tallest / 2;
      at[root] = Offset(_centre, middle);
      _side(root, right, rightHeight, middle, 1);
      _side(root, left, leftHeight, middle, -1);
      middle += tallest / 2 + 60;
    }
  }

  /// Height taken by [id] including its branches.
  double _span(String id) {
    final children = tree.childrenOf(id);
    final below = children.fold<double>(
      children.isEmpty ? 0 : -_rowGap,
      (sum, child) => sum + _span(child) + _rowGap,
    );
    return math.max(_height(id), below);
  }

  void _side(
    String parent,
    List<String> children,
    double total,
    double middle,
    int direction,
  ) {
    var top = middle - (total - _rowGap) / 2;
    final edge = at[parent]!.dx + direction * sizes[parent]!.width / 2;
    for (final child in children) {
      final span = _span(child);
      final width = sizes[child]!.width;
      at[child] = Offset(
        edge + direction * (_columnGap + width / 2),
        top + span / 2,
      );
      final below = tree.childrenOf(child);
      _side(
        child,
        below,
        below.fold(0, (sum, c) => sum + _span(c) + _rowGap),
        top + span / 2,
        direction,
      );
      top += span + _rowGap;
    }
  }

  MindMap result() => map.copyWith(
    nodes: [
      for (final n in map.nodes)
        n.copyWith(
          x: at[n.id]!.dx.clamp(90, canvasSize - 90),
          y: at[n.id]!.dy.clamp(40, canvasSize - 40),
        ),
    ],
  );
}

/// Free spot for a new idea under [parentId]: below its last branch, or
/// beside it, pushed down until nothing overlaps.
MindNode placeUnder(MindMap map, String parentId, MindNode draft) {
  final root = map.nodes.first;
  final parent = map.node(parentId)!;
  final parentRect = nodeRect(parent, isRoot: parent.id == root.id);
  final last = MapTree(map).childrenOf(parentId).lastOrNull;
  final size = nodeSize(draft);
  var rect = switch (last) {
    final id? => nodeRect(map.node(id)!).bottomLeft.translate(0, 12) & size,
    _ when map.layout == MapLayout.compact =>
      parentRect.bottomLeft.translate(_indent, 12) & size,
    _ =>
      Offset(
            parent.x < root.x
                ? parentRect.left - _columnGap - size.width
                : parentRect.right + _columnGap,
            parent.y - size.height / 2,
          ) &
          size,
  };
  final taken = [
    for (final n in map.nodes) nodeRect(n, isRoot: n.id == root.id).inflate(5),
  ];
  for (var i = 0; i < 80 && taken.any(rect.overlaps); i++) {
    rect = rect.translate(0, 14);
  }
  return draft.copyWith(
    x: rect.center.dx.clamp(90, canvasSize - 90),
    y: rect.center.dy.clamp(40, canvasSize - 40),
  );
}
