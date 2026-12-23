import 'dart:math';

import 'package:starchart/core/core.dart';

import '../../domain/moon_phase.dart';
import 'sky_map_painter.dart';

/// The moon as seen from the northern hemisphere.
class MoonDisc extends StatelessWidget {
  const MoonDisc({super.key, required this.phase, required this.size});

  final MoonPhase phase;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: phase.name,
    child: CustomPaint(
      size: Size.square(size),
      painter: _MoonPainter(phase.fraction),
    ),
  );
}

class _MoonPainter extends CustomPainter {
  const _MoonPainter(this.fraction);

  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final disc = Rect.fromCircle(center: Offset(r, r), radius: r);
    canvas.drawOval(disc, Paint()..color = const Color(0xFF2A2C45));
    final lit = moonShape(Offset(r, r), r, fraction);
    canvas
      ..save()
      ..clipPath(lit)
      ..drawOval(disc, Paint()..color = const Color(0xFFF1EDDF));
    final random = Random(9);
    for (var i = 0; i < 14; i++) {
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height,
        ),
        r * (0.05 + random.nextDouble() * 0.17),
        Paint()..color = const Color(0xFFCBC6B6).withValues(alpha: 0.55),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MoonPainter old) => old.fraction != fraction;
}
