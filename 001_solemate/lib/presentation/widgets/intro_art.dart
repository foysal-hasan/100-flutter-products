import 'package:solemate/core/core.dart';

import 'shoe_art.dart';

/// Three tilted pairs over a warm court, used on the intro and sign-in pages.
class IntroArt extends StatelessWidget {
  const IntroArt({super.key, this.isCompact = false});

  final bool isCompact;

  static const _pairs = [
    ('Basketball', Color(0xFF6A4C93), Color(0xFFD7F75B)),
    ('Trail', Color(0xFF1B7F79), Color(0xFFFFC857)),
    ('Running', Color(0xFFE4572E), Color(0xFFF4D9B0)),
  ];

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: ColoredBox(
      color: const Color(0xFF2A1A16),
      child: LayoutBuilder(
        builder: (context, box) {
          final width = isCompact ? box.maxHeight * 1.05 : box.maxWidth * 0.66;
          return Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: _CourtPainter())),
              for (final (i, (category, color, accent)) in _pairs.indexed)
                Align(
                  alignment: isCompact
                      ? Alignment(-0.85 + i * 0.85, i.isEven ? 0.15 : -0.35)
                      : Alignment(i.isEven ? -0.35 : 0.55, -0.72 + i * 0.7),
                  child: SizedBox(
                    width: width,
                    child: ShoeArt.raw(
                      color: color,
                      accent: accent,
                      category: category,
                      tilt: -0.28,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}

class _CourtPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFFE4572E).withValues(alpha: 0.4);
    final center = Offset(size.width * 0.5, size.height);
    for (var i = 1; i <= 6; i++) {
      canvas.drawCircle(center, size.longestSide * 0.17 * i, line);
    }
  }

  @override
  bool shouldRepaint(_CourtPainter old) => false;
}
