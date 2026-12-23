import 'dart:math' as math;

import 'package:volunteerly/core/core.dart';

/// Tree that gains one leaf for each hour given.
class ImpactTree extends StatelessWidget {
  const ImpactTree({super.key, required this.hours, this.height = 210});

  final double hours;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Impact tree with ${hours.floor()} leaves',
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: hours.floor().clamp(0, 160).toDouble()),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (_, leaves, _) => CustomPaint(
        size: Size(double.infinity, height),
        painter: _TreePainter(leaves.round()),
      ),
    ),
  );
}

class _TreePainter extends CustomPainter {
  const _TreePainter(this.leaves);

  final int leaves;

  static const _greens = [
    Color(0xFF86EFAC), Color(0xFFBBF7D0), Color(0xFFFDE68A), //
    Color(0xFF4ADE80), Color(0xFF6EE7B7),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final ground = Path()
      ..moveTo(0, size.height)
      ..quadraticBezierTo(
        size.width / 2,
        size.height - 34,
        size.width,
        size.height,
      )
      ..close();
    canvas.drawPath(ground, Paint()..color = const Color(0xFF14532D));

    final wood = Paint()
      ..color = const Color(0xFFD6B98C)
      ..strokeCap = StrokeCap.round;
    final tips = <(Offset, double)>[];
    void branch(Offset from, double angle, double length, int depth) {
      final to = from + Offset(math.cos(angle), math.sin(angle)) * length;
      canvas.drawLine(from, to, wood..strokeWidth = depth * depth * 0.55 + 1);
      if (depth <= 2) {
        tips
          ..add((to, angle))
          ..add((Offset.lerp(from, to, 0.55)!, angle + 0.9));
      }
      if (depth == 1) return;
      branch(to, angle - 0.46, length * 0.78, depth - 1);
      branch(to, angle + 0.4, length * 0.8, depth - 1);
    }

    branch(
      Offset(size.width / 2, size.height - 14),
      -math.pi / 2,
      size.height * 0.245,
      5,
    );
    final random = math.Random(4);
    for (var i = 0; i < leaves; i++) {
      final (tip, angle) = tips[(i * 11) % tips.length];
      final jitter =
          Offset(random.nextDouble() - 0.5, random.nextDouble() - 0.5) * 16;
      _leaf(
        canvas,
        tip + jitter,
        angle + (random.nextDouble() - 0.5) * 1.8,
        11 + random.nextDouble() * 6,
        _greens[i % _greens.length],
      );
    }
  }

  void _leaf(Canvas canvas, Offset at, double angle, double size, Color color) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(angle)
      ..drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(size * 0.5, -size * 0.55, size, 0)
          ..quadraticBezierTo(size * 0.5, size * 0.55, 0, 0),
        Paint()..color = color,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_TreePainter old) => old.leaves != leaves;
}
