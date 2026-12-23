import 'dart:math' as math;

import 'package:courseway/core/core.dart';

import '../../domain/course.dart';

/// Certificate on cream paper with a guilloche border and a seal.
class CertificateView extends StatelessWidget {
  const CertificateView({
    super.key,
    required this.name,
    required this.course,
    required this.teacher,
    required this.issued,
    required this.code,
  });

  final String name;
  final Course course;
  final String teacher;
  final String issued;
  final String code;

  static const _ink = Color(0xFF1E2B2A);
  static const _soft = Color(0xFF5B6B69);

  @override
  Widget build(BuildContext context) {
    final small = context.text.bodySmall?.copyWith(color: _soft);
    // Laid out at a fixed size and scaled, like a printed page.
    return FittedBox(
      child: SizedBox(
        width: 350,
        height: 460,
        child: CustomPaint(
          painter: _BorderPainter(Color(course.color)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(34, 38, 34, 32),
            child: Column(
              children: [
                Text(
                  'COURSEWAY',
                  style: context.text.labelLarge?.copyWith(
                    color: _ink,
                    letterSpacing: 4,
                  ),
                ),
                const Spacer(),
                Text('This certifies that', style: small),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    name,
                    style: context.text.headlineMedium?.copyWith(color: _ink),
                  ),
                ),
                const SizedBox(height: 8),
                Text('has completed', style: small),
                const SizedBox(height: 8),
                Text(
                  course.title,
                  textAlign: TextAlign.center,
                  style: context.text.titleLarge?.copyWith(
                    color: Color(course.color),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${course.lessons.length} lessons, a project and a final quiz',
                  textAlign: TextAlign.center,
                  style: small,
                ),
                const Spacer(),
                SizedBox.square(
                  dimension: 76,
                  child: CustomPaint(
                    painter: _SealPainter(Color(course.color)),
                    child: const Icon(
                      Icons.school_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ),
                const Spacer(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: _Signed(value: teacher, label: 'Teacher'),
                    ),
                    Expanded(
                      child: _Signed(value: issued, label: 'Date'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(code, style: small?.copyWith(letterSpacing: 1)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Signed extends StatelessWidget {
  const _Signed({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          value,
          style: context.text.titleSmall?.copyWith(color: CertificateView._ink),
        ),
      ),
      const SizedBox(height: 4),
      Container(height: 1, width: 96, color: const Color(0xFFB9C2BF)),
      const SizedBox(height: 4),
      Text(
        label,
        style: context.text.labelSmall?.copyWith(color: CertificateView._soft),
      ),
    ],
  );
}

class _BorderPainter extends CustomPainter {
  const _BorderPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final page = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(10),
    );
    canvas.drawRRect(page, Paint()..color = const Color(0xFFFFFCF3));
    final stroke = Paint()
      ..color = color.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    // Two opposite waves around the page edge.
    for (final phase in const [0.0, math.pi]) {
      final path = Path();
      final inner = (Offset.zero & size).deflate(16);
      final perimeter = 2 * (inner.width + inner.height);
      const step = 1.5;
      for (var d = 0.0; d <= perimeter; d += step) {
        final (point, normal) = _along(inner, d);
        final wave = math.sin(d / 9 + phase) * 5;
        final p = point + normal * wave;
        d == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, stroke);
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(25),
        const Radius.circular(3),
      ),
      stroke,
    );
  }

  /// Point at distance [d] along the edge of [r], with its outward normal.
  (Offset, Offset) _along(Rect r, double d) {
    if (d <= r.width) return (r.topLeft + Offset(d, 0), const Offset(0, -1));
    d -= r.width;
    if (d <= r.height) return (r.topRight + Offset(0, d), const Offset(1, 0));
    d -= r.height;
    if (d <= r.width) {
      return (r.bottomRight - Offset(d, 0), const Offset(0, 1));
    }
    return (
      r.bottomLeft - Offset(0, math.min(d - r.width, r.height)),
      const Offset(-1, 0),
    );
  }

  @override
  bool shouldRepaint(_BorderPainter old) => old.color != color;
}

class _SealPainter extends CustomPainter {
  const _SealPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outer = size.width / 2;
    final star = Path();
    const teeth = 28;
    for (var i = 0; i <= teeth * 2; i++) {
      final radius = i.isEven ? outer : outer * 0.9;
      final angle = i * math.pi / teeth;
      final p = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
    }
    canvas
      ..drawPath(star, Paint()..color = const Color(0xFFE0A03F))
      ..drawCircle(center, outer * 0.74, Paint()..color = color)
      ..drawCircle(
        center,
        outer * 0.66,
        Paint()
          ..color = Colors.white70
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
  }

  @override
  bool shouldRepaint(_SealPainter old) => old.color != color;
}
