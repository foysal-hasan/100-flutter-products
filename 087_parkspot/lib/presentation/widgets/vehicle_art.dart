import 'package:parkspot/core/core.dart';

import '../../domain/vehicle.dart';

/// Side view of a vehicle in its own colour.
class VehicleArt extends StatelessWidget {
  const VehicleArt({
    super.key,
    required this.kind,
    required this.color,
    this.width = 120,
  });

  final VehicleKind kind;
  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(width, width * 0.5),
    painter: _VehiclePainter(kind, color),
  );
}

class _VehiclePainter extends CustomPainter {
  const _VehiclePainter(this.kind, this.color);

  final VehicleKind kind;
  final Color color;

  static const _glass = Color(0xFF22304A);
  static const _tyre = Color(0xFF1A1D24);
  static const _rim = Color(0xFFC9D1DC);

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 120 x 60 grid.
    canvas
      ..save()
      ..scale(size.width / 120, size.height / 60)
      ..drawOval(
        const Rect.fromLTWH(8, 50, 104, 7),
        Paint()..color = Colors.black.withValues(alpha: 0.10),
      );
    if (kind == VehicleKind.motorcycle) {
      _motorcycle(canvas);
    } else {
      _car(canvas);
    }
    canvas.restore();
  }

  void _car(Canvas canvas) {
    final roof = switch (kind) {
      VehicleKind.van => const [
        (12.0, 28.0),
        (14.0, 9.0),
        (80.0, 9.0),
        (98.0, 28.0),
      ],
      VehicleKind.estate => const [
        (10.0, 28.0),
        (18.0, 12.0),
        (68.0, 12.0),
        (86.0, 28.0),
      ],
      _ => const [(20.0, 29.0), (36.0, 14.0), (66.0, 14.0), (84.0, 29.0)],
    };
    Path cabin(double inset) {
      final [a, b, c, d] = roof;
      return Path()
        ..moveTo(a.$1 + inset * 1.5, a.$2)
        ..lineTo(b.$1 + inset, b.$2 + inset)
        ..lineTo(c.$1 - inset * 0.5, c.$2 + inset)
        ..lineTo(d.$1 - inset * 1.7, d.$2)
        ..close();
    }

    final paint = Paint()
      ..color = color
      ..strokeWidth = 5
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(cabin(2), paint..style = PaintingStyle.fill)
      ..drawPath(cabin(2), paint..style = PaintingStyle.stroke)
      ..drawRRect(
        RRect.fromLTRBAndCorners(
          6,
          26,
          114,
          48,
          topLeft: const Radius.circular(8),
          topRight: const Radius.circular(13),
          bottomLeft: const Radius.circular(6),
          bottomRight: const Radius.circular(6),
        ),
        Paint()..color = color,
      )
      ..drawPath(cabin(4), Paint()..color = _glass)
      ..drawRect(
        Rect.fromLTRB(
          kind == VehicleKind.van ? 58 : 50,
          roof[1].$2 + 2,
          kind == VehicleKind.van ? 61.5 : 53.5,
          29,
        ),
        Paint()..color = color,
      )
      ..drawLine(
        const Offset(12, 38),
        const Offset(108, 38),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.12)
          ..strokeWidth = 1.4,
      )
      ..drawRRect(
        RRect.fromLTRBR(107, 30, 113, 35, const Radius.circular(2)),
        Paint()..color = const Color(0xFFFFE9A8),
      )
      ..drawRRect(
        RRect.fromLTRBR(6, 30, 10, 36, const Radius.circular(2)),
        Paint()..color = const Color(0xFFE5484D),
      );
    if (kind == VehicleKind.van) {
      // Panel sides instead of rear windows.
      canvas.drawRect(
        const Rect.fromLTWH(15, 11, 44, 18),
        Paint()..color = color,
      );
    }
    _wheel(canvas, const Offset(30, 47), 10);
    _wheel(canvas, const Offset(90, 47), 10);
  }

  void _motorcycle(Canvas canvas) {
    final frame = Paint()
      ..color = color
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(const Offset(30, 42), const Offset(56, 28), frame)
      ..drawLine(const Offset(56, 28), const Offset(80, 24), frame)
      ..drawLine(
        const Offset(78, 14),
        const Offset(92, 42),
        Paint()
          ..color = _rim
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      )
      ..drawLine(
        const Offset(34, 24),
        const Offset(56, 24),
        Paint()
          ..color = _glass
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round,
      )
      ..drawRRect(
        RRect.fromLTRBR(48, 30, 70, 44, const Radius.circular(5)),
        Paint()..color = const Color(0xFF6B7688),
      );
    _wheel(canvas, const Offset(28, 43), 13);
    _wheel(canvas, const Offset(94, 43), 13);
  }

  void _wheel(Canvas canvas, Offset centre, double radius) => canvas
    ..drawCircle(centre, radius, Paint()..color = _tyre)
    ..drawCircle(centre, radius * 0.52, Paint()..color = _rim)
    ..drawCircle(centre, radius * 0.18, Paint()..color = _tyre);

  @override
  bool shouldRepaint(_VehiclePainter old) =>
      old.kind != kind || old.color != color;
}
