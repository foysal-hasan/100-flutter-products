import 'dart:math' as math;

import 'package:mindbranch/core/core.dart';

import '../../domain/map_layout.dart';
import '../../domain/map_tree.dart';
import '../../domain/mind_map.dart';

/// Route from the edge of [from] to the edge of [to]: an elbow for stacked
/// lists, otherwise a curve between the facing sides. With [spine] the link
/// runs straight down from [from] and turns off beside [to].
Path linkPath(Rect from, Rect to, {bool spine = false}) {
  final path = Path();
  final x = from.center.dx;
  if (spine && to.top >= from.bottom && (to.left > x || to.right < x)) {
    final side = to.left > x ? 1 : -1;
    return path
      ..moveTo(x, from.bottom - 2)
      ..lineTo(x, to.center.dy - 10)
      ..quadraticBezierTo(x, to.center.dy, x + side * 10, to.center.dy)
      ..lineTo(side > 0 ? to.left : to.right, to.center.dy);
  }
  final stacked =
      to.top >= from.bottom && to.left > from.left && to.left < from.center.dx;
  if (stacked) {
    final x = from.left + 14;
    final radius = math.min(10.0, to.left - x);
    return path
      ..moveTo(x, from.bottom - 2)
      ..lineTo(x, to.center.dy - radius)
      ..quadraticBezierTo(x, to.center.dy, x + radius, to.center.dy)
      ..lineTo(to.left, to.center.dy);
  }
  if (to.top >= from.bottom || to.bottom <= from.top) {
    final down = to.top >= from.bottom;
    final a = down ? from.bottomCenter : from.topCenter;
    final b = down ? to.topCenter : to.bottomCenter;
    final overlap = to.left < from.right && to.right > from.left;
    if (overlap || (a.dy - b.dy).abs() > 30) {
      final mid = (a.dy + b.dy) / 2;
      if (overlap || (a.dx - b.dx).abs() < from.width) {
        return path
          ..moveTo(a.dx, a.dy)
          ..cubicTo(a.dx, mid, b.dx, mid, b.dx, b.dy);
      }
    }
  }
  final right = to.center.dx > from.center.dx;
  final a = right ? from.centerRight : from.centerLeft;
  final b = right ? to.centerLeft : to.centerRight;
  final mid = (a.dx + b.dx) / 2;
  return path
    ..moveTo(a.dx, a.dy)
    ..cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
}

/// Curve of a cross-reference, bowed so it does not run along branches.
Path crossPath(Rect from, Rect to) {
  final a = from.center;
  final b = to.center;
  final normal = Offset(b.dy - a.dy, a.dx - b.dx) * 0.22;
  final control = (a + b) / 2 + normal;
  return Path()
    ..moveTo(a.dx, a.dy)
    ..quadraticBezierTo(control.dx, control.dy, b.dx, b.dy);
}

void paintLinks(Canvas canvas, MindMap map, {required double width}) {
  final tree = MapTree(map);
  final visible = tree.flatten(visibleOnly: true);
  final rects = {
    for (final n in visible)
      n.id: nodeRect(n, isRoot: n.id == map.nodes.first.id),
  };
  Paint stroke(int color, double alpha) => Paint()
    ..color = Color(color).withValues(alpha: alpha)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = width;
  for (final link in tree.crossLinks) {
    final from = rects[link.from];
    final to = rects[link.to];
    if (from == null || to == null) continue;
    for (final metric in crossPath(from, to).computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 11) {
        canvas.drawPath(
          metric.extractPath(d, d + 5),
          stroke(map.node(link.from)!.color, 0.75),
        );
      }
    }
  }
  // Nearest branches last, so that each colour shows on a shared spine.
  for (final node in visible.reversed) {
    final parent = rects[tree.parent[node.id]];
    if (parent == null) continue;
    final spine = map.layout == MapLayout.compact && tree.depth[node.id] == 1;
    canvas.drawPath(
      linkPath(parent, rects[node.id]!, spine: spine),
      stroke(node.color, spine ? 1 : 0.6),
    );
  }
}

class LinkPainter extends CustomPainter {
  const LinkPainter(this.map, this.dotColor);

  final MindMap map;

  /// Background grid; hidden when null.
  final Color? dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (dotColor case final color?) {
      final dot = Paint()..color = color;
      for (var x = 20.0; x < size.width; x += 40) {
        for (var y = 20.0; y < size.height; y += 40) {
          canvas.drawCircle(Offset(x, y), 1.3, dot);
        }
      }
    }
    paintLinks(canvas, map, width: 2.5);
  }

  @override
  bool shouldRepaint(LinkPainter old) =>
      old.map != map || old.dotColor != dotColor;
}

/// Area covered by the visible ideas.
Rect mapBounds(MindMap map) {
  final root = map.nodes.firstOrNull;
  if (root == null) return Rect.zero;
  return MapTree(map)
      .flatten(visibleOnly: true)
      .map((n) => nodeRect(n, isRoot: n.id == root.id))
      .reduce((a, b) => a.expandToInclude(b));
}

/// Miniature of a whole map, scaled to fit without distortion.
class MapPreviewPainter extends CustomPainter {
  const MapPreviewPainter(this.map, {this.withText = false, this.ink});

  final MindMap map;
  final bool withText;
  final TextStyle? ink;

  @override
  void paint(Canvas canvas, Size size) {
    if (map.nodes.isEmpty) return;
    final bounds = mapBounds(map).inflate(24);
    final scale = math.min(
      1.0,
      math.min(size.width / bounds.width, size.height / bounds.height),
    );
    canvas
      ..clipRect(Offset.zero & size)
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(-bounds.center.dx, -bounds.center.dy);
    paintLinks(canvas, map, width: withText ? 2.5 : 5);
    final tree = MapTree(map);
    for (final n in tree.flatten(visibleOnly: true)) {
      final root = n.id == map.nodes.first.id;
      final rect = nodeRect(n, isRoot: root);
      final deep = tree.depth[n.id]! > 1;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(16)),
        Paint()
          ..color = deep
              ? Color.lerp(Color(n.color), Colors.white, 0.72)!
              : Color(n.color),
      );
      if (!withText) continue;
      final text = TextPainter(
        text: TextSpan(
          text: n.text,
          style: ink?.copyWith(
            color: deep
                ? Color.lerp(Color(n.color), Colors.black, 0.4)
                : Colors.white,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        maxLines: 3,
        ellipsis: '…',
      )..layout(maxWidth: rect.width - 12);
      text
        ..paint(canvas, rect.center - text.size.center(Offset.zero))
        ..dispose();
    }
  }

  @override
  bool shouldRepaint(MapPreviewPainter old) => old.map != map;
}
