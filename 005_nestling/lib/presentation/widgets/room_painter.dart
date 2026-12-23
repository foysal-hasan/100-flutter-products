import 'dart:math' as math;

import 'package:nestling/core/core.dart';

import '../../domain/floor_plan.dart';

/// Floor, walls, door swing, window and wall lengths.
class RoomPainter extends CustomPainter {
  const RoomPainter({
    required this.plan,
    required this.scale,
    required this.margin,
    required this.wall,
    required this.floor,
    required this.line,
    required this.glass,
    required this.labels,
    required this.style,
  });

  final RoomPlan plan;
  final double scale;
  final double margin;
  final Color wall;
  final Color floor;
  final Color line;
  final Color glass;
  final (String, String)? labels;
  final TextStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final room = Rect.fromLTWH(
      margin,
      margin,
      plan.widthCm * scale,
      plan.depthCm * scale,
    );
    canvas.drawRect(room, Paint()..color = floor);
    final grid = Paint()
      ..color = line
      ..strokeWidth = 0.7;
    for (var cm = 50.0; cm < plan.widthCm; cm += 50) {
      final x = margin + cm * scale;
      canvas.drawLine(Offset(x, room.top), Offset(x, room.bottom), grid);
    }
    for (var cm = 50.0; cm < plan.depthCm; cm += 50) {
      final y = margin + cm * scale;
      canvas.drawLine(Offset(room.left, y), Offset(room.right, y), grid);
    }
    canvas.drawRect(
      room.inflate(2.5),
      Paint()
        ..color = wall
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    _window(canvas, room);
    _door(canvas, room);
    if (labels != null) _drawLabels(canvas, room, labels!);
  }

  /// End points of [opening] on its wall.
  (Offset, Offset) _ends(Opening opening, Rect room) {
    final from = opening.offsetCm * scale;
    final to = from + opening.widthCm * scale;
    return switch (opening.wall) {
      Wall.top => (
        room.topLeft + Offset(from, -2.5),
        room.topLeft + Offset(to, -2.5),
      ),
      Wall.bottom => (
        room.bottomLeft + Offset(from, 2.5),
        room.bottomLeft + Offset(to, 2.5),
      ),
      Wall.left => (
        room.topLeft + Offset(-2.5, from),
        room.topLeft + Offset(-2.5, to),
      ),
      Wall.right => (
        room.topRight + Offset(2.5, from),
        room.topRight + Offset(2.5, to),
      ),
    };
  }

  void _window(Canvas canvas, Rect room) {
    final (a, b) = _ends(plan.window, room);
    canvas
      ..drawLine(
        a,
        b,
        Paint()
          ..color = floor
          ..strokeWidth = 5,
      )
      ..drawLine(
        a,
        b,
        Paint()
          ..color = glass
          ..strokeWidth = 2.5,
      );
  }

  void _door(Canvas canvas, Rect room) {
    final (a, b) = _ends(plan.door, room);
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = floor
        ..strokeWidth = 6,
    );
    final radius = (b - a).distance;
    final inward = switch (plan.door.wall) {
      Wall.top => const Offset(0, 1),
      Wall.bottom => const Offset(0, -1),
      Wall.left => const Offset(1, 0),
      Wall.right => const Offset(-1, 0),
    };
    final start = (b - a).direction;
    var sweep = inward.direction - start;
    if (sweep > math.pi) sweep -= math.pi * 2;
    if (sweep < -math.pi) sweep += math.pi * 2;
    final arc = Rect.fromCircle(center: a, radius: radius);
    canvas
      ..drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..arcTo(arc, start, sweep, false)
          ..close(),
        Paint()..color = wall.withValues(alpha: 0.07),
      )
      ..drawArc(
        arc,
        start,
        sweep,
        false,
        Paint()
          ..color = wall.withValues(alpha: 0.4)
          ..style = PaintingStyle.stroke,
      )
      ..drawLine(
        a,
        a + inward * radius,
        Paint()
          ..color = wall
          ..strokeWidth = 2,
      );
  }

  void _drawLabels(Canvas canvas, Rect room, (String, String) labels) {
    TextPainter layout(String text) => TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final width = layout(labels.$1);
    width.paint(
      canvas,
      Offset(room.center.dx - width.width / 2, room.bottom + 9),
    );
    final depth = layout(labels.$2);
    canvas
      ..save()
      ..translate(
        room.left - 9 - depth.height,
        room.center.dy + depth.width / 2,
      )
      ..rotate(-math.pi / 2);
    depth.paint(canvas, Offset.zero);
    canvas.restore();
  }

  @override
  bool shouldRepaint(RoomPainter old) =>
      old.plan != plan || old.scale != scale || old.wall != wall;
}
