import 'package:subtrack/core/core.dart';

/// Pink to violet headline panel with soft light spots.
class GlowPanel extends StatelessWidget {
  const GlowPanel({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    borderRadius: BorderRadius.circular(26),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: CustomPaint(
        painter: const GlowPainter(),
        child: Padding(padding: const EdgeInsets.all(20), child: child),
      ),
    ),
  );
}

class GlowPainter extends CustomPainter {
  const GlowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas
      ..clipRect(rect)
      ..drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFC81E6A), Color(0xFF6D28D9)],
          ).createShader(rect),
      );
    for (final (x, y, r) in const [(0.92, 0.05, 0.34), (0.7, 1.0, 0.22)]) {
      canvas.drawCircle(
        Offset(size.width * x, size.height * y),
        size.width * r,
        Paint()..color = Colors.white.withValues(alpha: 0.07),
      );
    }
  }

  @override
  bool shouldRepaint(GlowPainter old) => false;
}
