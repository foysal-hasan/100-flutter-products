import 'package:parcelo/core/core.dart';

/// Dashed road between two towns with a van at the current progress.
class RouteStrip extends StatelessWidget {
  const RouteStrip({super.key, required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 26,
    width: double.infinity,
    child: CustomPaint(
      painter: _RoadPainter(progress, color, context.colors.outline),
      child: Align(
        alignment: Alignment(progress.clamp(0.0, 1.0) * 2 - 1, 0),
        child: CircleAvatar(
          radius: 13,
          backgroundColor: color,
          child: Icon(
            progress >= 1 ? Icons.check_rounded : Icons.local_shipping_rounded,
            size: 15,
            color: context.colors.surfaceContainerLow,
          ),
        ),
      ),
    ),
  );
}

class _RoadPainter extends CustomPainter {
  const _RoadPainter(this.progress, this.color, this.track);

  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final reached = size.width * progress;
    final paint = Paint()
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(2, y), Offset(reached, y), paint..color = color);
    for (var x = reached + 20; x < size.width - 4; x += 12) {
      canvas.drawLine(
        Offset(x, y),
        Offset(x + 4, y),
        paint..color = track.withValues(alpha: 0.45),
      );
    }
  }

  @override
  bool shouldRepaint(_RoadPainter old) =>
      old.progress != progress || old.color != color || old.track != track;
}
