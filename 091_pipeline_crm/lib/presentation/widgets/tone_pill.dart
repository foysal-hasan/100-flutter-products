import 'package:pipeline_crm/core/core.dart';

extension LegibleColor on BuildContext {
  /// [color] lightened for dark surfaces, unchanged on light ones.
  Color legible(Color color) {
    if (Theme.of(this).brightness == Brightness.light) return color;
    final hsl = HSLColor.fromColor(color);
    return hsl.lightness >= 0.68 ? color : hsl.withLightness(0.7).toColor();
  }
}

/// [Pill] whose colour stays readable in dark mode.
class TonePill extends StatelessWidget {
  const TonePill(this.label, {super.key, this.color, this.icon});

  final String label;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Pill(
    label,
    icon: icon,
    color: color == null ? null : context.legible(color!),
  );
}
