import 'package:snapgrid/core/core.dart';

import '../../domain/photo.dart';
import 'scene_painter.dart';

/// Draws a [Photo] with its edit applied.
class PhotoView extends StatelessWidget {
  const PhotoView(this.photo, {super.key, this.label});

  final Photo photo;
  final String? label;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: label,
    child: RepaintBoundary(
      child: ColorFiltered(
        colorFilter: ColorFilter.matrix(photo.look.matrix),
        child: CustomPaint(
          painter: ScenePainter(photo),
          foregroundPainter: _Vignette(photo.look.vignette),
          child: const SizedBox.expand(),
        ),
      ),
    ),
  );
}

class _Vignette extends CustomPainter {
  const _Vignette(this.amount);

  final double amount;

  @override
  void paint(Canvas canvas, Size size) {
    if (amount <= 0) return;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: 0.85,
          stops: const [0.45, 1],
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: amount.clamp(0, 1) * 0.85),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_Vignette old) => old.amount != amount;
}
