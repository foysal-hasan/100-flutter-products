import 'package:pageturner/core/core.dart';

import 'cover_scenes.dart';

/// Linocut cover in one cloth colour and foil, on a sheet of 1 by 1.5 units.
class CoverPainter extends CustomPainter {
  const CoverPainter({required this.motif, required this.color});

  final String motif;
  final Color color;

  static const foil = CoverScenes.foil;

  @override
  void paint(Canvas canvas, Size size) {
    final scenes = CoverScenes(color);
    canvas
      ..clipRect(Offset.zero & size)
      ..save()
      ..scale(size.width, size.height / 1.5)
      ..drawRect(const Rect.fromLTRB(0, 0, 1, 1.5), Paint()..color = color)
      ..drawRect(
        const Rect.fromLTRB(0, 0, .065, 1.5),
        Paint()..color = scenes.shade(-.1),
      )
      ..drawRect(
        const Rect.fromLTRB(.105, .055, .955, 1.445),
        scenes.stroke(.008),
      )
      ..drawRect(
        const Rect.fromLTRB(.125, .075, .935, 1.425),
        scenes.stroke(.004),
      )
      ..clipRect(const Rect.fromLTRB(.13, .08, .93, 1.42));
    scenes.draw(canvas, motif);
    canvas.restore();
  }

  @override
  bool shouldRepaint(CoverPainter old) =>
      old.motif != motif || old.color != color;
}
