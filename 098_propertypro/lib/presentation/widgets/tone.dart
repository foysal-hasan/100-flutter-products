import 'package:propertypro/core/core.dart';

extension ToneContext on BuildContext {
  /// [color] lightened in dark mode so coloured text stays readable.
  Color tone(Color color) {
    if (Theme.of(this).brightness == Brightness.light) return color;
    final hsl = HSLColor.fromColor(color);
    return hsl.lightness >= 0.68 ? color : hsl.withLightness(0.70).toColor();
  }
}
