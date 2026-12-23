import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../../domain/geometry.dart';
import 'paper_painter.dart';

/// A page as it was scanned: cropped, flattened, filtered, rotated and signed.
class PaperView extends StatelessWidget {
  const PaperView({
    super.key,
    required this.page,
    this.kind = DocumentKind.note,
    this.hasShadow = true,
  });

  final DocPage page;
  final DocumentKind kind;
  final bool hasShadow;

  static const aspect = 0.75;

  @override
  Widget build(BuildContext context) => RotatedBox(
    quarterTurns: page.quarterTurns,
    child: AspectRatio(
      aspectRatio: aspect,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(3),
          boxShadow: [
            if (hasShadow)
              const BoxShadow(
                color: Color(0x2E0B1F1D),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: ColorFiltered(
            colorFilter: _filterOf(page.filter),
            child: CustomPaint(
              size: Size.infinite,
              painter: _PagePainter(page: page, kind: kind),
            ),
          ),
        ),
      ),
    ),
  );

  static ColorFilter _filterOf(PageFilter filter) => switch (filter) {
    PageFilter.original => const ColorFilter.mode(
      Colors.transparent,
      BlendMode.dst,
    ),
    // Lifts the paper to white and keeps ink colours.
    PageFilter.enhanced => const ColorFilter.matrix([
      1.18, 0, 0, 0, -14, //
      0, 1.20, 0, 0, -14, //
      0, 0, 1.27, 0, -14, //
      0, 0, 0, 1, 0,
    ]),
    PageFilter.grey => const ColorFilter.matrix([
      0.25, 0.69, 0.08, 0, 6, //
      0.25, 0.69, 0.08, 0, 6, //
      0.25, 0.69, 0.08, 0, 6, //
      0, 0, 0, 1, 0,
    ]),
    PageFilter.blackWhite => const ColorFilter.matrix([
      0.75, 2.07, 0.24, 0, -430, //
      0.75, 2.07, 0.24, 0, -430, //
      0.75, 2.07, 0.24, 0, -430, //
      0, 0, 0, 1, 0,
    ]),
  };
}

/// [Matrix4] that draws through [map], from unit square to unit square, on a
/// canvas of [size].
Matrix4 projection(Homography map, Size size) {
  final m = map.m;
  final unit = Matrix4(
    m[0],
    m[3],
    0,
    m[6], //
    m[1],
    m[4],
    0,
    m[7], //
    0,
    0,
    1,
    0, //
    m[2],
    m[5],
    0,
    m[8],
  );
  return Matrix4.diagonal3Values(size.width, size.height, 1)
    ..multiply(unit)
    ..multiply(Matrix4.diagonal3Values(1 / size.width, 1 / size.height, 1));
}

class _PagePainter extends CustomPainter {
  const _PagePainter({required this.page, required this.kind});

  final DocPage page;
  final DocumentKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (page.crop != Quad.full) {
      // Anything outside the sheet shows the desk.
      canvas
        ..drawRect(Offset.zero & size, Paint()..color = deskColor)
        ..transform(
          projection(Homography.toQuad(page.crop).inverse, size).storage,
        );
    }
    paintSheet(canvas, size, lines: page.lines, kind: kind);
    canvas.restore();
    for (final stamp in page.stamps) {
      paintStrokes(
        canvas,
        stampRect(stamp.center, stamp.width, size),
        stamp.strokes,
        Color(stamp.colorValue),
      );
    }
  }

  @override
  bool shouldRepaint(_PagePainter old) => old.page != page || old.kind != kind;
}

/// Box of a stamp on a page of [size]. Signatures are twice as wide as tall.
Rect stampRect(Point center, double width, Size size) => Rect.fromCenter(
  center: Offset(center.x * size.width, center.y * size.height),
  width: width * size.width,
  height: width * size.width / 2,
);

/// Draws handwriting with rounded joins inside [box].
void paintStrokes(
  Canvas canvas,
  Rect box,
  List<List<Point>> strokes,
  Color color,
) {
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = math.max(1, box.width * 0.018);
  for (final stroke in strokes) {
    final points = [
      for (final p in stroke)
        box.topLeft + Offset(p.x * box.width, p.y * box.height),
    ];
    if (points.length == 1) {
      canvas.drawPoints(ui.PointMode.points, points, paint);
      continue;
    }
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length - 1; i++) {
      final middle = (points[i] + points[i + 1]) / 2;
      path.quadraticBezierTo(points[i].dx, points[i].dy, middle.dx, middle.dy);
    }
    path.lineTo(points.last.dx, points.last.dy);
    canvas.drawPath(path, paint);
  }
}
