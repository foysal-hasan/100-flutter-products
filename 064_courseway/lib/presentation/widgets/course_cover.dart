import 'dart:math' as math;

import 'package:courseway/core/core.dart';

import '../../domain/course.dart';

/// Book-like cover with a pattern that depends on the category.
class CourseCover extends StatelessWidget {
  const CourseCover({
    super.key,
    required this.course,
    this.width = 84,
    this.height = 104,
    this.showTitle = false,
  });

  final Course course;
  final double width;
  final double height;
  final bool showTitle;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: const BorderRadius.horizontal(
      left: Radius.circular(4),
      right: Radius.circular(10),
    ),
    child: SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _CoverPainter(Color(course.color), course.category),
        child: showTitle
            ? Padding(
                padding: const EdgeInsets.fromLTRB(22, 14, 12, 12),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    course.title,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium?.copyWith(
                      color: Colors.white,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              )
            : null,
      ),
    ),
  );
}

class _CoverPainter extends CustomPainter {
  const _CoverPainter(this.color, this.category);

  final Color color;
  final String category;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas
      ..clipRect(rect)
      ..drawRect(rect, Paint()..color = color);
    final light = Paint()..color = Colors.white.withValues(alpha: 0.22);
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.34)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size.width * 0.035;
    switch (category) {
      case 'Design':
        _circles(canvas, size, light, line);
      case 'Code':
        _lines(canvas, size, line);
      case 'Business':
        _bars(canvas, size, light);
      default:
        _waves(canvas, size, line);
    }
    // Spine.
    canvas.drawRect(
      Rect.fromLTWH(0, 0, math.max(6, size.width * 0.075), size.height),
      Paint()..color = Colors.black.withValues(alpha: 0.18),
    );
  }

  void _circles(Canvas canvas, Size size, Paint light, Paint line) {
    final r = size.width * 0.34;
    canvas
      ..drawCircle(Offset(size.width * 0.82, size.height * 0.74), r, light)
      ..drawCircle(Offset(size.width * 0.52, size.height * 0.86), r, light)
      ..drawCircle(Offset(size.width * 0.82, size.height * 0.74), r, line);
  }

  void _lines(Canvas canvas, Size size, Paint line) {
    const widths = [0.5, 0.34, 0.42, 0.22];
    for (final (i, w) in widths.indexed) {
      final x = size.width * (i.isEven ? 0.24 : 0.36);
      final y = size.height * (0.58 + i * 0.11);
      canvas.drawLine(Offset(x, y), Offset(x + size.width * w, y), line);
    }
  }

  void _bars(Canvas canvas, Size size, Paint light) {
    const heights = [0.16, 0.26, 0.22, 0.4];
    final w = size.width * 0.14;
    for (final (i, h) in heights.indexed) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            size.width * 0.2 + i * w * 1.35,
            size.height * (0.95 - h),
            w,
            size.height * h,
          ),
          Radius.circular(w * 0.25),
        ),
        light,
      );
    }
  }

  void _waves(Canvas canvas, Size size, Paint line) {
    for (var i = 0; i < 4; i++) {
      final y = size.height * (0.6 + i * 0.1);
      final path = Path()..moveTo(size.width * 0.16, y);
      for (var x = 0.16; x < 1; x += 0.21) {
        path.relativeQuadraticBezierTo(
          size.width * 0.105,
          size.height * (((x / 0.21).round()).isEven ? -0.06 : 0.06),
          size.width * 0.21,
          0,
        );
      }
      canvas.drawPath(path, line);
    }
  }

  @override
  bool shouldRepaint(_CoverPainter old) =>
      old.color != color || old.category != category;
}
