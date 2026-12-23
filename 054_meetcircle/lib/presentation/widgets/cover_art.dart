import 'dart:math' as math;

import 'package:meetcircle/core/core.dart';

import '../../domain/meetup.dart';

extension CategoryStyle on Category {
  IconData get icon => switch (this) {
    Category.music => Icons.album_rounded,
    Category.food => Icons.ramen_dining_rounded,
    Category.outdoors => Icons.terrain_rounded,
    Category.tech => Icons.memory_rounded,
    Category.art => Icons.brush_rounded,
    Category.games => Icons.casino_rounded,
  };

  Color get color => switch (this) {
    Category.music => const Color(0xFF6D28D9),
    Category.food => const Color(0xFFC2410C),
    Category.outdoors => const Color(0xFF15803D),
    Category.tech => const Color(0xFF1D4ED8),
    Category.art => const Color(0xFFBE185D),
    Category.games => const Color(0xFFB45309),
  };
}

/// Poster drawn from the category and [seed], so every event looks its own.
class CoverArt extends StatelessWidget {
  const CoverArt({
    super.key,
    required this.category,
    required this.seed,
    this.radius = 0,
  });

  CoverArt.of(Meetup event, {super.key, this.radius = 0})
    : category = event.category,
      seed = event.title.codeUnits.fold(7, (a, b) => (a * 31 + b) % 99991);

  final Category category;
  final int seed;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: CustomPaint(
      painter: _CoverPainter(category, seed),
      child: const SizedBox.expand(),
    ),
  );
}

class _CoverPainter extends CustomPainter {
  const _CoverPainter(this.category, this.seed);

  final Category category;
  final int seed;

  static const _cream = Color(0xFFFFF1DC);
  static const _sun = Color(0xFFFFB648);

  Color _tint(double amount) => amount >= 0
      ? Color.lerp(category.color, _cream, amount)!
      : Color.lerp(category.color, const Color(0xFF1C0F0A), -amount)!;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed);
    canvas
      ..clipRect(Offset.zero & size)
      ..drawColor(category.color, BlendMode.src);
    switch (category) {
      case Category.music:
        _records(canvas, size, random);
      case Category.food:
        _plates(canvas, size, random);
      case Category.outdoors:
        _hills(canvas, size, random);
      case Category.tech:
        _tiles(canvas, size, random);
      case Category.art:
        _strokes(canvas, size, random);
      case Category.games:
        _dice(canvas, size, random);
    }
  }

  Paint _fill(Color color) => Paint()..color = color;

  void _records(Canvas canvas, Size size, math.Random random) {
    final r = size.longestSide * 0.36;
    final center = Offset(
      size.width * (0.62 + random.nextDouble() * 0.2),
      size.height * (0.35 + random.nextDouble() * 0.3),
    );
    canvas.drawCircle(
      Offset(size.width * 0.12, size.height * 0.9),
      r * 0.7,
      _fill(_tint(0.22)),
    );
    canvas.drawCircle(center, r, _fill(_tint(-0.65)));
    for (var i = 1; i < 6; i++) {
      canvas.drawCircle(
        center,
        r * (0.4 + i * 0.1),
        Paint()
          ..color = _tint(0.35).withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.012,
      );
    }
    canvas
      ..drawCircle(center, r * 0.34, _fill(_sun))
      ..drawCircle(center, r * 0.05, _fill(_tint(-0.65)));
  }

  void _plates(Canvas canvas, Size size, math.Random random) {
    final r = size.shortestSide * 0.42;
    for (var i = 0; i < 4; i++) {
      final center = Offset(
        size.width * (0.1 + i * 0.3),
        size.height * (i.isEven ? 0.3 : 0.75) + random.nextDouble() * 12,
      );
      canvas
        ..drawCircle(center, r, _fill(i.isEven ? _cream : _tint(0.3)))
        ..drawCircle(center, r * 0.72, _fill(i.isEven ? _sun : _tint(-0.35)));
      for (var k = 0; k < 5; k++) {
        final angle = k * math.pi * 2 / 5 + random.nextDouble();
        canvas.drawCircle(
          center + Offset(math.cos(angle), math.sin(angle)) * r * 0.4,
          r * 0.13,
          _fill(k.isEven ? _tint(-0.1) : const Color(0xFF3F8F4F)),
        );
      }
    }
  }

  void _hills(Canvas canvas, Size size, math.Random random) {
    canvas.drawCircle(
      Offset(
        size.width * (0.6 + random.nextDouble() * 0.25),
        size.height * 0.3,
      ),
      size.shortestSide * 0.2,
      _fill(_sun),
    );
    for (var layer = 0; layer < 4; layer++) {
      final base = size.height * (0.48 + layer * 0.15);
      final path = Path()..moveTo(0, size.height);
      final phase = random.nextDouble() * 6;
      for (var step = 0; step <= 30; step++) {
        final t = step / 30;
        path.lineTo(
          t * size.width,
          base - math.sin(t * 5 + phase + layer) * size.height * 0.10,
        );
      }
      canvas.drawPath(
        path
          ..lineTo(size.width, size.height)
          ..close(),
        _fill(_tint(0.45 - layer * 0.3)),
      );
    }
  }

  void _tiles(Canvas canvas, Size size, math.Random random) {
    final cell = size.shortestSide / 4;
    for (var x = 0; x * cell < size.width; x++) {
      for (var y = 0; y * cell < size.height; y++) {
        final pick = random.nextInt(6);
        final rect = Rect.fromLTWH(x * cell, y * cell, cell, cell);
        final color = switch (pick) {
          0 => _sun,
          1 => _tint(0.45),
          2 => _tint(-0.45),
          3 => _cream,
          _ => null,
        };
        if (color == null) continue;
        pick.isEven
            ? canvas.drawRect(rect.deflate(cell * 0.06), _fill(color))
            : canvas.drawCircle(rect.center, cell * 0.44, _fill(color));
      }
    }
  }

  void _strokes(Canvas canvas, Size size, math.Random random) {
    final colors = [_sun, _cream, _tint(0.4), _tint(-0.45)];
    for (var i = 0; i < 6; i++) {
      final y = size.height * (0.08 + i * 0.18);
      final path = Path()
        ..moveTo(-20, y + random.nextDouble() * 30)
        ..cubicTo(
          size.width * 0.3,
          y - 60 * random.nextDouble(),
          size.width * 0.6,
          y + 70 * random.nextDouble(),
          size.width + 20,
          y - 20 + random.nextDouble() * 40,
        );
      canvas.drawPath(
        path,
        Paint()
          ..color = colors[i % 4]
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = size.height * (0.06 + random.nextDouble() * 0.09),
      );
    }
  }

  void _dice(Canvas canvas, Size size, math.Random random) {
    final side = size.shortestSide * 0.56;
    for (var i = 0; i < 3; i++) {
      canvas
        ..save()
        ..translate(
          size.width * (0.16 + i * 0.36),
          size.height * (i == 1 ? 0.72 : 0.36),
        )
        ..rotate((random.nextDouble() - 0.5) * 1.1)
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: side, height: side),
            Radius.circular(side * 0.2),
          ),
          _fill([_cream, _sun, _tint(-0.5)][i]),
        );
      final pip = _fill(i == 2 ? _cream : _tint(-0.5));
      final d = side * 0.26;
      final value = 1 + random.nextInt(6);
      final spots = [
        if (value.isOdd) Offset.zero,
        if (value > 1) ...[Offset(-d, -d), Offset(d, d)],
        if (value > 3) ...[Offset(d, -d), Offset(-d, d)],
        if (value == 6) ...[Offset(-d, 0), Offset(d, 0)],
      ];
      for (final spot in spots) {
        canvas.drawCircle(spot, side * 0.085, pip);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_CoverPainter old) =>
      old.category != category || old.seed != seed;
}
