part of 'plant_art.dart';

extension _Forms on _PlantPainter {
  void _tree(Canvas c) {
    c.drawLine(
      const Offset(50, 92),
      const Offset(50, 34),
      Paint()
        ..color = const Color(0xFF7A5C43)
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round,
    );
    final random = math.Random(4);
    for (var i = 0; i < 22; i++) {
      final angle = i * 2.4;
      final radius = 4 + math.sqrt(i) * 5.6;
      _at(
        c,
        50 + math.cos(angle) * radius,
        36 + math.sin(angle) * radius * 0.92,
        angle + math.pi / 2 + (random.nextDouble() - 0.5) * 0.5,
        () => c
          ..drawPath(
            _PlantPainter._leaf(17, 7),
            Paint()..color = _PlantPainter._greens[i % 3],
          )
          ..drawLine(Offset.zero, const Offset(0, -14), _PlantPainter._vein),
      );
    }
  }

  void _fronds(
    Canvas c, {
    required int count,
    required double spread,
    required double length,
    required double leaflet,
  }) {
    for (var i = 0; i < count; i++) {
      final t = i / (count - 1) * 2 - 1;
      final reach = length * (1 - 0.2 * t.abs()) * (i.isEven ? 1 : 0.8);
      final bend = t * 16;
      Offset along(double s) => Offset(
        50 + t * 6 + math.sin(t * spread) * reach * s + bend * s * s,
        92 - math.cos(t * spread) * reach * s + s * s * 10 * t.abs(),
      );
      final green = Paint()
        ..color = _PlantPainter._greens[i % 3]
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = leaflet > 10 ? 2.4 : 2.1;
      for (var step = 3; step <= 14; step++) {
        final s = step / 14;
        final at = along(s);
        final direction = (along(s) - along(s - 0.05)).direction;
        final size = leaflet * math.sin(math.pi * (0.18 + s * 0.78));
        for (final side in [-1.0, 1.0]) {
          c.drawLine(
            at,
            at + Offset.fromDirection(direction + side * 0.95, size),
            green,
          );
        }
      }
      _stem(c, along(0), along(0.98), width: 1);
    }
  }

  void _round(Canvas c) {
    const leaves = [
      (20.0, 52.0, 13.0),
      (80.0, 50.0, 13.0),
      (33.0, 30.0, 14.0),
      (68.0, 27.0, 15.0),
      (50.0, 14.0, 12.5),
      (50.0, 48.0, 15.5),
    ];
    for (final (i, (x, y, radius)) in leaves.indexed) {
      _stem(c, const Offset(50, 92), Offset(x, y));
      final center = Offset(x, y);
      c.drawCircle(
        center,
        radius,
        Paint()..color = _PlantPainter._greens[i % 3],
      );
      for (var stripe = -2; stripe <= 2; stripe++) {
        c.drawArc(
          Rect.fromCenter(
            center: center + Offset(0, stripe * radius * 0.32 + radius * 0.3),
            width: radius * 1.5,
            height: radius * 0.7,
          ),
          math.pi,
          math.pi,
          false,
          _PlantPainter._vein,
        );
      }
    }
  }

  void _rosette(Canvas c) {
    for (var i = 0; i < 11; i++) {
      final t = (i.isEven ? i : 10 - i) / 10 * 2 - 1;
      final length = 52 - 14 * t.abs();
      _at(c, 50 + t * 9, 94, t * 1.05, () {
        c.drawPath(
          _PlantPainter._leaf(length, 6.4),
          Paint()
            ..color = Color.lerp(
              _PlantPainter._mid,
              _PlantPainter._fresh,
              i / 10,
            )!,
        );
        for (var dot = 1; dot < 6; dot++) {
          c.drawLine(
            Offset(-3.2 + dot * 0.3, -length * dot / 7),
            Offset(3.2 - dot * 0.3, -length * dot / 7),
            _PlantPainter._vein,
          );
        }
      });
    }
  }

  void _lily(Canvas c) {
    for (var i = 0; i < 9; i++) {
      final t = i / 8 * 2 - 1;
      _at(c, 50 + t * 8, 92, t * 1.1, () {
        final length = 54.0 - (i.isOdd ? 12 : 0);
        c
          ..drawPath(
            _PlantPainter._leaf(length, 9.5),
            Paint()..color = _PlantPainter._greens[i % 3],
          )
          ..drawLine(
            Offset.zero,
            Offset(0, -length * 0.88),
            _PlantPainter._vein,
          );
      });
    }
    for (final (x, y, angle) in [(36.0, 18.0, -0.3), (62.0, 10.0, 0.25)]) {
      _stem(c, const Offset(50, 88), Offset(x, y + 12));
      _at(c, x, y + 14, angle, () {
        c
          ..drawPath(
            _PlantPainter._leaf(23, 9),
            Paint()..color = const Color(0xFFFDFBF3),
          )
          ..drawPath(
            _PlantPainter._leaf(23, 9),
            Paint()
              ..color = const Color(0x22000000)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.8,
          )
          ..drawRRect(
            RRect.fromLTRBR(-1.6, -14, 1.6, -3, const Radius.circular(2)),
            Paint()..color = const Color(0xFFE8C547),
          );
      });
    }
  }

  void _trailing(Canvas c) {
    const vines = [
      (30.0, 4.0, 124.0),
      (40.0, 26.0, 104.0),
      (60.0, 76.0, 110.0),
      (70.0, 97.0, 126.0),
    ];
    for (var i = 0; i < 7; i++) {
      final t = i / 6 * 2 - 1;
      _at(
        c,
        50 + t * 16,
        91,
        t * 1.2,
        () => c.drawPath(
          _PlantPainter._leaf(26 - 6 * t.abs(), 9),
          Paint()..color = _PlantPainter._greens[i % 3],
        ),
      );
    }
    for (final (i, (start, end, bottom)) in vines.indexed) {
      Offset along(double s) => Offset(
        start + (end - start) * math.sin(s * math.pi / 2),
        90 - 12 * math.sin(s * math.pi) + (bottom - 90) * s * s,
      );
      final vine = Path()..moveTo(start, 90);
      for (var step = 1; step <= 10; step++) {
        vine.lineTo(along(step / 10).dx, along(step / 10).dy);
      }
      c.drawPath(
        vine,
        Paint()
          ..color = _PlantPainter._deep
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
      for (var step = 2; step <= 10; step += 2) {
        final at = along(step / 10);
        _at(
          c,
          at.dx,
          at.dy,
          (step % 4 == 0 ? 1 : -1) * 0.8 + math.pi,
          () => c.drawPath(
            _PlantPainter._leaf(12, 5.5),
            Paint()..color = _PlantPainter._greens[(step ~/ 2 + i) % 3],
          ),
        );
      }
    }
  }
}
