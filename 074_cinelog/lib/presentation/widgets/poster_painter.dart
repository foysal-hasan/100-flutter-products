import 'dart:math' as math;

import 'package:cinelog/core/core.dart';

import 'poster_ink.dart';
import 'poster_scenes.dart';
import 'poster_scenes_more.dart';

/// Paints a poster scene on a sheet of 1 by 1.5 units, with a printed grain.
class PosterPainter extends CustomPainter {
  const PosterPainter({required this.motif, required this.color});

  final String motif;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = PosterInk(color);
    canvas
      ..clipRect(Offset.zero & size)
      ..save()
      ..scale(size.width, size.height / 1.5)
      ..drawRect(
        const Rect.fromLTRB(0, 0, 1, 1.5),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [ink.fill(.3).color, ink.fill(.52, 12).color],
          ).createShader(const Rect.fromLTRB(0, 0, 1, 1.5)),
      );
    (posterScenes[motif] ?? morePosterScenes[motif] ?? posterScenes['planet']!)(
      canvas,
      ink,
    );
    _grain(canvas);
    canvas.restore();
  }

  static void _grain(Canvas canvas) {
    final random = math.Random(4);
    final paint = Paint()..color = Colors.white.withValues(alpha: .07);
    for (var i = 0; i < 160; i++) {
      canvas.drawCircle(
        Offset(random.nextDouble(), random.nextDouble() * 1.5),
        .0035,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(PosterPainter old) =>
      old.motif != motif || old.color != color;
}
