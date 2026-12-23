import 'package:hydrate/core/core.dart';

import '../../domain/hydration.dart';

const beverageIcons = <String, IconData>{
  'water': Icons.water_drop_rounded,
  'bubbles': Icons.bubble_chart_rounded,
  'tea': Icons.emoji_food_beverage_rounded,
  'coffee': Icons.coffee_rounded,
  'glass': Icons.local_drink_rounded,
  'can': Icons.local_bar_rounded,
  'sport': Icons.sports_gymnastics_rounded,
  'blend': Icons.blender_rounded,
};

const beverageColors = [
  0xFF0EA5E9,
  0xFF14B8A6,
  0xFF65A30D,
  0xFFF59E0B,
  0xFFDC2626,
  0xFFDB2777,
  0xFF8B5CF6,
];

/// Round icon in the drink's own colour.
class BeverageBadge extends StatelessWidget {
  const BeverageBadge(this.beverage, {super.key, this.size = 44});

  final Beverage beverage;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = beverageTone(context, beverage);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      child: Icon(
        beverageIcons[beverage.icon] ?? Icons.water_drop_rounded,
        color: color,
        size: size * 0.5,
      ),
    );
  }
}

/// The drink's colour, lifted in dark mode so that browns stay visible.
Color beverageTone(BuildContext context, Beverage beverage) {
  final color = Color(beverage.color);
  if (Theme.of(context).brightness == Brightness.light) return color;
  final hsl = HSLColor.fromColor(color);
  return hsl.lightness >= 0.6 ? color : hsl.withLightness(0.64).toColor();
}
