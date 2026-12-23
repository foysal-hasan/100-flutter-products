import 'package:forkful/core/core.dart';

/// Stylised street map with the rider at [progress] along the route.
class RouteMap extends StatelessWidget {
  const RouteMap({super.key, required this.progress, this.height = 210});

  final double progress;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: CustomPaint(
      size: Size(double.infinity, height),
      painter: _MapPainter(
        progress,
        context.colors.primary,
        Theme.of(context).brightness == Brightness.dark,
      ),
    ),
  );
}

class _MapPainter extends CustomPainter {
  const _MapPainter(this.progress, this.accent, this.dark);

  final double progress;
  final Color accent;
  final bool dark;

  void _icon(Canvas canvas, IconData icon, Offset at, double size, Color c) {
    final painter = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: size,
          color: c,
        ),
      ),
    )..layout();
    painter
      ..paint(canvas, at - Offset(painter.width / 2, painter.height / 2))
      ..dispose();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final land = dark ? const Color(0xFF23262D) : const Color(0xFFECEEEA);
    final road = dark ? const Color(0xFF363B45) : Colors.white;
    final park = dark ? const Color(0xFF263A2B) : const Color(0xFFCFE6C3);
    final water = dark ? const Color(0xFF1F3442) : const Color(0xFFBFDDEB);
    final w = size.width;
    final h = size.height;
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = land)
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.52, h * 0.55, w * 0.24, h * 0.3),
          const Radius.circular(12),
        ),
        Paint()..color = park,
      )
      ..drawPath(
        Path()
          ..moveTo(0, h * 0.02)
          ..quadraticBezierTo(w * 0.22, h * 0.24, w * 0.3, 0)
          ..lineTo(0, 0)
          ..close(),
        Paint()..color = water,
      );
    final major = Paint()
      ..color = road
      ..strokeWidth = 11;
    final minor = Paint()
      ..color = road
      ..strokeWidth = 5;
    for (final x in const [0.16, 0.48, 0.8]) {
      canvas.drawLine(Offset(w * x, 0), Offset(w * x - 18, h), major);
    }
    for (final x in const [0.05, 0.27, 0.37, 0.6, 0.7, 0.92]) {
      canvas.drawLine(Offset(w * x, 0), Offset(w * x - 18, h), minor);
    }
    for (final y in const [0.3, 0.88]) {
      canvas.drawLine(Offset(0, h * y), Offset(w, h * y + 8), major);
    }
    for (final y in const [0.14, 0.5, 0.7]) {
      canvas.drawLine(Offset(0, h * y), Offset(w, h * y + 8), minor);
    }
    final start = Offset(w * 0.14, h * 0.72);
    final end = Offset(w * 0.83, h * 0.32);
    final route = Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(w * 0.46, h * 0.735)
      ..lineTo(w * 0.47, h * 0.33)
      ..lineTo(end.dx, end.dy + h * 0.02);
    final line = Paint()
      ..color = accent.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(route, line);
    final metric = route.computeMetrics().first;
    final travelled = metric.length * progress;
    canvas.drawPath(metric.extractPath(0, travelled), line..color = accent);
    _pin(canvas, start, Icons.storefront_rounded);
    _pin(canvas, end, Icons.home_rounded);
    if (progress > 0 && progress < 1) {
      final rider = metric.getTangentForOffset(travelled)!.position;
      canvas
        ..drawCircle(rider, 24, Paint()..color = accent.withValues(alpha: 0.2))
        ..drawCircle(rider, 17, Paint()..color = accent);
      _icon(
        canvas,
        Icons.delivery_dining_rounded,
        rider,
        20,
        dark ? const Color(0xFF14151A) : Colors.white,
      );
    }
  }

  void _pin(Canvas canvas, Offset at, IconData icon) {
    final ink = dark ? Colors.white : const Color(0xFF22252B);
    canvas
      ..drawCircle(at, 17, Paint()..color = ink)
      ..drawCircle(
        at,
        14.5,
        Paint()..color = dark ? const Color(0xFF22252B) : Colors.white,
      );
    _icon(canvas, icon, at, 17, ink);
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.progress != progress || old.accent != accent || old.dark != dark;
}
