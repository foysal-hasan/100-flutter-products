import 'package:nutrilog/core/core.dart';

const _styles = <String, (IconData, Color)>{
  'Grains': (Icons.grain_rounded, Color(0xFFC98A2B)),
  'Protein': (Icons.egg_alt_rounded, Color(0xFFE5674C)),
  'Dairy': (Icons.icecream_rounded, Color(0xFF4C8DD9)),
  'Fruit': (Icons.spa_rounded, Color(0xFFD94F70)),
  'Vegetables': (Icons.eco_rounded, Color(0xFF4F9A3A)),
  'Pantry': (Icons.kitchen_rounded, Color(0xFF8E6BBF)),
  'Snacks': (Icons.cookie_rounded, Color(0xFFA0683C)),
};

/// Tinted square with the category's icon.
class FoodBadge extends StatelessWidget {
  const FoodBadge(this.category, {super.key, this.size = 44});

  final String category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (icon, color) =
        _styles[category] ??
        (Icons.restaurant_rounded, const Color(0xFF65A30D));
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, size: size * 0.52, color: color),
    );
  }
}

/// Round plate drawn from a recipe's colour.
class PlateArt extends StatelessWidget {
  const PlateArt(this.color, {super.key, this.size = 56, this.seed = 0});

  final int color;
  final double size;
  final int seed;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _PlatePainter(
      Color(color),
      seed,
      context.colors.surfaceContainerLow,
      context.colors.outlineVariant,
    ),
  );
}

class _PlatePainter extends CustomPainter {
  const _PlatePainter(this.color, this.seed, this.plate, this.rim);

  final Color color;
  final int seed;
  final Color plate;
  final Color rim;

  static const _bits = [
    Color(0xFF4F9A3A),
    Color(0xFFF0A92B),
    Color(0xFFE5674C),
    Color(0xFFFFF3D6),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2;
    canvas
      ..drawCircle(center, r, Paint()..color = rim)
      ..drawCircle(center, r * 0.96, Paint()..color = plate)
      ..drawCircle(center, r * 0.72, Paint()..color = color)
      ..save()
      ..clipPath(
        Path()..addOval(Rect.fromCircle(center: center, radius: r * 0.72)),
      )
      ..drawCircle(
        center.translate(-r * 0.3, r * 0.35),
        r * 0.5,
        Paint()..color = Colors.white.withValues(alpha: 0.22),
      );
    for (var i = 0; i < 11; i++) {
      final n = (i * 37 + seed * 53) % 100 / 100;
      final m = (i * 61 + seed * 29) % 100 / 100;
      canvas.drawCircle(
        center.translate((n - 0.5) * r * 1.2, (m - 0.5) * r * 1.2),
        r * (0.06 + n * 0.07),
        Paint()..color = _bits[(i + seed) % _bits.length],
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PlatePainter old) =>
      old.color != color || old.seed != seed || old.plate != plate;
}
