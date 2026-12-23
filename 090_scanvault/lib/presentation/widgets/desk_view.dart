import 'package:scanvault/core/core.dart';

import '../../data/demo_camera.dart';
import '../../domain/document.dart';
import '../../domain/geometry.dart';
import 'paper_painter.dart';
import 'paper_view.dart';

/// Picture of the demo camera: a sheet on a wooden desk, in perspective.
class DeskView extends StatelessWidget {
  const DeskView({
    super.key,
    required this.sheet,
    required this.kind,
    this.outline,
  });

  final DeskSheet sheet;
  final DocumentKind kind;

  /// Selection drawn over the picture.
  final Quad? outline;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.infinite,
    painter: _DeskPainter(sheet, kind, outline, context.colors.tertiary),
  );
}

class _DeskPainter extends CustomPainter {
  const _DeskPainter(this.sheet, this.kind, this.outline, this.accent);

  final DeskSheet sheet;
  final DocumentKind kind;
  final Quad? outline;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = deskColor);
    for (var i = 0; i < 6; i++) {
      final y = size.height * i / 6;
      canvas
        ..drawRect(
          Rect.fromLTWH(0, y, size.width, size.height / 6 - 2),
          Paint()
            ..color = i.isEven
                ? const Color(0xFF7A5B44)
                : const Color(0xFF735440),
        )
        ..drawLine(
          Offset(0, y + size.height * 0.05),
          Offset(size.width, y + size.height * 0.07),
          Paint()
            ..color = const Color(0x22301D10)
            ..strokeWidth = 2,
        );
    }
    final outlinePath = _path(sheet.quad, size);
    canvas
      ..drawPath(
        outlinePath.shift(const Offset(5, 9)),
        Paint()
          ..color = const Color(0x66000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
      )
      ..save()
      ..transform(projection(Homography.toQuad(sheet.quad), size).storage);
    paintSheet(canvas, size, lines: sheet.lines, kind: kind);
    canvas.restore();

    final selection = outline;
    if (selection == null) return;
    final area = _path(selection, size);
    canvas
      ..drawPath(area, Paint()..color = accent.withValues(alpha: 0.12))
      ..drawPath(
        area,
        Paint()
          ..color = accent
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 3,
      );
  }

  static Path _path(Quad quad, Size size) => Path()
    ..addPolygon([
      for (final c in quad.corners) Offset(c.x * size.width, c.y * size.height),
    ], true);

  @override
  bool shouldRepaint(_DeskPainter old) =>
      old.sheet != sheet || old.outline != outline || old.accent != accent;
}
