import 'dart:math';

import 'package:starchart/core/core.dart';

/// Onboarding illustration: a star dome over a hill with a figure drawn in.
class DomeArtwork extends StatelessWidget {
  const DomeArtwork({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: CustomPaint(painter: _DomePainter(accent: context.colors.tertiary)),
  );
}

class _DomePainter extends CustomPainter {
  const _DomePainter({required this.accent});

  final Color accent;

  /// The Plough, as fractions of the canvas.
  static const _plough = [
    Offset(0.14, 0.26),
    Offset(0.29, 0.22),
    Offset(0.41, 0.28),
    Offset(0.53, 0.33),
    Offset(0.57, 0.46),
    Offset(0.78, 0.45),
    Offset(0.80, 0.30),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF090A1A), Color(0xFF312E81), Color(0xFF8E6BB8)],
          stops: [0, 0.65, 1],
        ).createShader(rect),
    );
    final random = Random(11);
    for (var i = 0; i < 150; i++) {
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height * 0.8,
        ),
        0.5 + random.nextDouble() * 1.1,
        Paint()
          ..color = Colors.white.withValues(
            alpha: 0.2 + random.nextDouble() * 0.6,
          ),
      );
    }
    Offset at(int i) =>
        Offset(_plough[i].dx * size.width, _plough[i].dy * size.height);
    final line = Paint()
      ..color = const Color(0xFFA5B4FC)
      ..strokeWidth = 1.6;
    for (final (a, b) in const [
      (0, 1),
      (1, 2),
      (2, 3),
      (3, 4),
      (4, 5),
      (5, 6),
      (6, 3),
    ]) {
      canvas.drawLine(at(a), at(b), line);
    }
    for (var i = 0; i < _plough.length; i++) {
      canvas
        ..drawCircle(
          at(i),
          11,
          Paint()..color = Colors.white.withValues(alpha: 0.16),
        )
        ..drawCircle(at(i), 4.5, Paint()..color = Colors.white);
    }
    final hill = Path()
      ..moveTo(0, size.height * 0.84)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.72,
        size.width * 0.62,
        size.height * 0.83,
      )
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height * 0.91,
        size.width,
        size.height * 0.82,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(hill, Paint()..color = const Color(0xFF0C0D20));
    // A telescope on its tripod.
    final foot = Offset(size.width * 0.34, size.height * 0.765);
    final leg = Paint()
      ..color = const Color(0xFF0C0D20)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final top = foot.translate(0, -size.height * 0.075);
    canvas
      ..drawLine(top, foot.translate(-14, 8), leg)
      ..drawLine(top, foot.translate(14, 8), leg)
      ..drawLine(
        top.translate(-20, 14),
        top.translate(28, -22),
        Paint()
          ..color = accent
          ..strokeWidth = 9
          ..strokeCap = StrokeCap.round,
      );
  }

  @override
  bool shouldRepaint(_DomePainter old) => old.accent != accent;
}
