import 'package:propertypro/core/core.dart';

import '../../domain/property.dart';

/// Schematic floor plan sized from the number of rooms.
class FloorPlan extends StatelessWidget {
  const FloorPlan(this.home, {super.key, required this.sizeLabel});

  final Property home;
  final String Function(int sqft) sizeLabel;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1.35,
    child: CustomPaint(
      painter: _PlanPainter(
        rooms: planRooms(home),
        label: sizeLabel,
        wall: context.colors.onSurface,
        fill: context.colors.surfaceContainerLow,
        tint: context.colors.primary.withValues(alpha: 0.08),
        text: context.text.labelSmall!,
      ),
    ),
  );
}

class PlanRoom {
  const PlanRoom(this.name, this.rect, this.sqft);

  final String name;

  /// Position within a unit square.
  final Rect rect;
  final int sqft;
}

/// Living space on the left, bedrooms and bathrooms stacked on the right.
List<PlanRoom> planRooms(Property home) {
  const split = 0.5;
  final rooms = <(String, Rect)>[
    ('Living room', const Rect.fromLTRB(0, 0, split, 0.58)),
    ('Kitchen', const Rect.fromLTRB(0, 0.58, split * 0.62, 1)),
    ('Hall', const Rect.fromLTRB(split * 0.62, 0.58, split, 1)),
  ];
  final baths = home.baths.clamp(1, 3);
  final beds = home.beds;
  final bedWidth = baths > 0 ? 0.33 : 0.5;
  for (var i = 0; i < beds; i++) {
    rooms.add((
      'Bed ${i + 1}',
      Rect.fromLTRB(split, i / beds, split + bedWidth, (i + 1) / beds),
    ));
  }
  for (var i = 0; i < baths; i++) {
    rooms.add((
      'Bath',
      Rect.fromLTRB(split + bedWidth, i / baths, 1, (i + 1) / baths),
    ));
  }
  return [
    for (final (name, rect) in rooms)
      PlanRoom(name, rect, (rect.width * rect.height * home.sqft).round()),
  ];
}

class _PlanPainter extends CustomPainter {
  const _PlanPainter({
    required this.rooms,
    required this.label,
    required this.wall,
    required this.fill,
    required this.tint,
    required this.text,
  });

  final List<PlanRoom> rooms;
  final String Function(int sqft) label;
  final Color wall;
  final Color fill;
  final Color tint;
  final TextStyle text;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = wall
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    final bounds = (Offset.zero & size).deflate(3);
    canvas.drawRect(bounds, Paint()..color = fill);
    for (final (i, room) in rooms.indexed) {
      final r = Rect.fromLTRB(
        bounds.left + room.rect.left * bounds.width,
        bounds.top + room.rect.top * bounds.height,
        bounds.left + room.rect.right * bounds.width,
        bounds.top + room.rect.bottom * bounds.height,
      );
      if (i.isEven) canvas.drawRect(r, Paint()..color = tint);
      canvas.drawRect(r, stroke);
      final tall = r.height > 44 && r.width > 56;
      final painter = TextPainter(
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        maxLines: 2,
        text: TextSpan(
          text: tall ? '${room.name}\n${label(room.sqft)}' : room.name,
          style: text.copyWith(color: wall),
        ),
      )..layout(maxWidth: r.width - 6);
      painter.paint(
        canvas,
        r.center - Offset(painter.width / 2, painter.height / 2),
      );
      painter.dispose();
    }
    canvas.drawRect(bounds, stroke..strokeWidth = 5);
  }

  @override
  bool shouldRepaint(_PlanPainter old) =>
      old.rooms != rooms || old.wall != wall;
}
