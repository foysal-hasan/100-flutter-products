import 'dart:math' as math;

import 'package:ridewave/core/core.dart';

import '../../domain/place.dart';

/// Static base map: blocks, parks, river and streets.
class CityPainter extends CustomPainter {
  const CityPainter({required this.dark});

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final land = dark ? const Color(0xFF171C23) : const Color(0xFFEDEEEA);
    final block = dark ? const Color(0xFF1F2630) : const Color(0xFFE2E4DF);
    final park = dark ? const Color(0xFF1B3327) : const Color(0xFFCDE6C8);
    final water = dark ? const Color(0xFF17324B) : const Color(0xFFB9DCF3);
    final road = dark ? const Color(0xFF2E3743) : Colors.white;
    final edge = dark ? const Color(0xFF10141A) : const Color(0xFFD9DBD5);
    final w = size.width;
    final h = size.height;

    canvas.drawRect(Offset.zero & size, Paint()..color = land);
    const xs = [0.0, ...CityGrid.columns, 1.0];
    const ys = [0.0, ...CityGrid.rows, 1.0];
    final random = math.Random(7);
    for (var c = 0; c < xs.length - 1; c++) {
      for (var r = 0; r < ys.length - 1; r++) {
        final cell = Rect.fromLTRB(
          xs[c] * w,
          ys[r] * h,
          xs[c + 1] * w,
          ys[r + 1] * h,
        ).deflate(8);
        if ((c == 3 && r == 1) || (c == 0 && r == 4) || (c == 4 && r == 4)) {
          _park(canvas, cell, park, random);
        } else {
          _buildings(canvas, cell, block, random);
        }
      }
    }
    final river = Path()
      ..moveTo(-10, h * 0.34)
      ..cubicTo(w * 0.22, h * 0.36, w * 0.24, h * 0.52, w * 0.42, h * 0.52)
      ..cubicTo(w * 0.62, h * 0.52, w * 0.6, h * 0.7, w * 0.8, h * 0.7)
      ..cubicTo(w * 0.92, h * 0.7, w * 0.94, h * 0.66, w + 10, h * 0.68);
    canvas.drawPath(
      river,
      Paint()
        ..color = water
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(16, h * 0.055),
    );
    void line(Offset a, Offset b, double width) => canvas
      ..drawLine(
        a,
        b,
        Paint()
          ..color = edge
          ..strokeWidth = width + 1.6,
      )
      ..drawLine(
        a,
        b,
        Paint()
          ..color = road
          ..strokeWidth = width,
      );
    for (var i = 0; i < CityGrid.columns.length; i++) {
      final x = CityGrid.columns[i] * w;
      line(Offset(x, 0), Offset(x, h), i.isEven ? 6 : 9);
    }
    for (var i = 0; i < CityGrid.rows.length; i++) {
      final y = CityGrid.rows[i] * h;
      line(Offset(0, y), Offset(w, y), i.isOdd ? 9 : 6);
    }
    // Hide outlines where streets cross.
    final fill = Paint()..color = road;
    for (final x in CityGrid.columns) {
      for (final y in CityGrid.rows) {
        canvas.drawCircle(Offset(x * w, y * h), 5.4, fill);
      }
    }
  }

  void _park(Canvas canvas, Rect cell, Color color, math.Random random) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(cell, const Radius.circular(8)),
      Paint()..color = color,
    );
    final tree = Paint()
      ..color = Color.lerp(color, const Color(0xFF3F8F52), 0.35)!;
    for (var i = 0; i < 9; i++) {
      canvas.drawCircle(
        Offset(
          cell.left + 6 + random.nextDouble() * math.max(1, cell.width - 12),
          cell.top + 6 + random.nextDouble() * math.max(1, cell.height - 12),
        ),
        2.5 + random.nextDouble() * 1.8,
        tree,
      );
    }
  }

  void _buildings(Canvas canvas, Rect cell, Color color, math.Random random) {
    if (cell.width < 6 || cell.height < 6) return;
    final columns = math.max(1, (cell.width / 24).round());
    final rows = math.max(1, (cell.height / 24).round());
    final paint = Paint()..color = color;
    for (var c = 0; c < columns; c++) {
      for (var r = 0; r < rows; r++) {
        if (random.nextDouble() < 0.12) continue;
        final lot = Rect.fromLTWH(
          cell.left + c * cell.width / columns,
          cell.top + r * cell.height / rows,
          cell.width / columns - 3,
          cell.height / rows - 3,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              lot.left,
              lot.top,
              lot.width * (0.75 + random.nextDouble() * 0.25),
              lot.height * (0.75 + random.nextDouble() * 0.25),
            ),
            const Radius.circular(3),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(CityPainter old) => old.dark != dark;
}
