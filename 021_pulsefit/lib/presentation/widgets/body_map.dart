import 'package:pulsefit/core/core.dart';

/// Front and back silhouettes with each muscle tinted by its level, 0 to 1.
class BodyMap extends StatelessWidget {
  const BodyMap({
    super.key,
    required this.levels,
    this.color,
    this.idle,
    this.height = 220,
  });

  final Map<String, double> levels;
  final Color? color;

  /// Colour of untrained parts.
  final Color? idle;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Muscle map',
    child: CustomPaint(
      size: Size(height, height),
      painter: _BodyMapPainter(
        levels,
        color ?? context.colors.primary,
        idle ?? context.colors.onSurface.withValues(alpha: 0.10),
      ),
    ),
  );
}

class _BodyMapPainter extends CustomPainter {
  const _BodyMapPainter(this.levels, this.color, this.idle);

  final Map<String, double> levels;
  final Color color;
  final Color idle;

  @override
  void paint(Canvas canvas, Size size) {
    // Each figure is drawn in a 100 x 220 box.
    final scale = size.height / 220;
    canvas
      ..translate((size.width - 220 * scale) / 2, 0)
      ..scale(scale);
    _figure(canvas, front: true);
    canvas.translate(120, 0);
    _figure(canvas, front: false);
  }

  Paint _tone(String? muscle) {
    final level = (levels[muscle] ?? 0).clamp(0.0, 1.0);
    return Paint()
      ..color = level == 0
          ? idle
          : Color.lerp(idle, color, 0.35 + level * 0.65)!;
  }

  void _figure(Canvas canvas, {required bool front}) {
    void box(
      String? muscle,
      double left,
      double top,
      double right,
      double bottom, [
      double radius = 6,
    ]) {
      final paint = _tone(muscle);
      final shape = RRect.fromLTRBR(
        left,
        top,
        right,
        bottom,
        Radius.circular(radius),
      );
      canvas.drawRRect(shape, paint);
    }

    void pair(
      String? muscle,
      double left,
      double top,
      double right,
      double bottom, [
      double radius = 6,
    ]) {
      box(muscle, left, top, right, bottom, radius);
      box(muscle, 100 - right, top, 100 - left, bottom, radius);
    }

    canvas.drawOval(const Rect.fromLTRB(39, 2, 61, 29), _tone(null));
    box(null, 44, 31, 56, 38, 3);
    pair('Shoulders', 17, 40, 32, 57, 8);
    if (front) {
      pair('Chest', 34, 41, 49, 63);
      for (final top in const [66.0, 77.0, 88.0]) {
        pair('Core', 38, top, 49, top + 9, 3);
      }
      pair(null, 34, 67, 36.5, 95, 1.2);
    } else {
      pair('Back', 34, 41, 49, 68);
      pair('Back', 36, 70, 49, 84, 5);
      box('Core', 38, 86, 62, 97, 4);
    }
    pair('Arms', 14, 60, 25, 86, 5.5);
    pair('Arms', 11, 89, 21, 115, 5);
    pair(null, 9, 118, 19, 128, 4);
    pair('Legs', 34, 100, 49, 152, 7);
    pair('Legs', 35, 156, 47, 200, 6);
    pair(null, 33, 203, 47, 211, 4);
  }

  @override
  bool shouldRepaint(_BodyMapPainter old) =>
      old.levels != levels || old.color != color || old.idle != idle;
}
