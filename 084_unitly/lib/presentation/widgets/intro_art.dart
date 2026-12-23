import 'package:unitly/core/core.dart';

/// Two rulers, one distance: centimetres above, inches below.
class RulerArtwork extends StatelessWidget {
  const RulerArtwork({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: ColoredBox(
      color: const Color(0xFF0B5F59),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: FittedBox(
                  child: Column(
                    children: [
                      Text(
                        '5 ft 11 in',
                        style: context.text.titleLarge?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 26,
                        ),
                      ),
                      Text(
                        '180.34 cm',
                        style: context.text.displayMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 190,
            width: double.infinity,
            child: CustomPaint(
              painter: _RulerPainter(
                context.text.titleSmall!.copyWith(
                  color: const Color(0xFF0B3B37),
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
        ],
      ),
    ),
  );
}

class _RulerPainter extends CustomPainter {
  const _RulerPainter(this.label);

  final TextStyle label;

  @override
  void paint(Canvas canvas, Size size) {
    final cm = size.width / 9.4;
    final half = size.height / 2 - 6;
    _ruler(
      canvas,
      Rect.fromLTWH(0, 0, size.width, half),
      const Color(0xFFFFFFFF),
      cm,
      10,
      isDown: true,
    );
    _ruler(
      canvas,
      Rect.fromLTWH(0, half + 12, size.width, half),
      const Color(0xFFFFD98A),
      cm * 2.54,
      8,
      isDown: false,
    );
  }

  void _ruler(
    Canvas canvas,
    Rect rect,
    Color color,
    double unit,
    int parts, {
    required bool isDown,
  }) {
    canvas.drawRect(rect, Paint()..color = color);
    final tick = Paint()
      ..color = const Color(0xFF0B3B37)
      ..strokeWidth = 1.6;
    final edge = isDown ? rect.bottom : rect.top;
    final direction = isDown ? -1 : 1;
    const start = 14.0;
    for (var i = 0; start + i * unit / parts < rect.right; i++) {
      final x = start + i * unit / parts;
      final length = i % parts == 0
          ? 30.0
          : i % (parts ~/ 2) == 0
          ? 21.0
          : 12.0;
      canvas.drawLine(
        Offset(x, edge),
        Offset(x, edge + direction * length),
        tick,
      );
      if (i % parts == 0) {
        final painter = TextPainter(
          text: TextSpan(text: '${i ~/ parts}', style: label),
          textDirection: TextDirection.ltr,
        )..layout();
        painter
          ..paint(
            canvas,
            Offset(
              x - (i == 0 ? 4 : painter.width / 2),
              isDown ? edge - 52 : edge + 34,
            ),
          )
          ..dispose();
      }
    }
  }

  @override
  bool shouldRepaint(_RulerPainter old) => old.label != label;
}

/// A recipe line shown in cups and in grams.
class KitchenArtwork extends StatelessWidget {
  const KitchenArtwork({super.key});

  static const _lines = [
    ('Plain flour', '2 cup', '250 g'),
    ('White sugar', '1/2 cup', '101 g'),
    ('Milk', '1 1/4 cup', '305 g'),
    ('Butter', '3 tbsp', '43 g'),
  ];

  @override
  Widget build(BuildContext context) => ArtTile(
    color: const Color(0xFFB4570C),
    seed: 5,
    radius: 24,
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (name, cups, grams) in _lines)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(name, style: context.text.titleSmall),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(cups, style: context.text.bodyMedium),
                        ),
                        Text(
                          grams,
                          style: context.text.titleMedium?.copyWith(
                            color: context.colors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
