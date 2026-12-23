import 'units.dart';

/// How people write a value with more than one unit, such as 5 ft 11 1/4 in.
/// Null when the category has no such form.
({String label, String text})? mixedForm(UnitCategory category, double base) {
  if (!base.isFinite || base < 0 || base > 1e12) return null;
  switch (category) {
    case UnitCategory.length:
      // Nobody gives a marathon in feet and inches.
      if (base > 100) return null;
      final sixteenths = (base / 0.0254 * 16).round();
      final feet = sixteenths ~/ 192;
      final rest = fractionText(sixteenths % 192, 16);
      return (
        label: 'Feet and inches',
        text: feet == 0 ? '$rest in' : '$feet ft $rest in',
      );
    case UnitCategory.mass:
      final ounces = (base / 0.028349523125 * 10).round();
      final pounds = ounces ~/ 160;
      final rest = formatValue((ounces % 160) / 10);
      return (
        label: 'Pounds and ounces',
        text: pounds == 0 ? '$rest oz' : '$pounds lb $rest oz',
      );
    case UnitCategory.time:
      final seconds = base.round();
      final parts = [
        (seconds ~/ 86400, 'd'),
        (seconds ~/ 3600 % 24, 'h'),
        (seconds ~/ 60 % 60, 'min'),
        (seconds % 60, 's'),
      ].where((p) => p.$1 > 0);
      return (
        label: 'Days to seconds',
        text: parts.isEmpty
            ? '0 s'
            : parts.map((p) => '${p.$1} ${p.$2}').join(' '),
      );
    case UnitCategory.angle:
      final seconds = (base * 57.29577951308232 * 3600).round();
      return (
        label: 'Degrees and minutes',
        text:
            '${seconds ~/ 3600}° ${seconds ~/ 60 % 60}′ '
            '${seconds % 60}″',
      );
    default:
      return null;
  }
}

/// `35/16` becomes `2 3/16`.
String fractionText(int numerator, int denominator) {
  final whole = numerator ~/ denominator;
  final rest = numerator % denominator;
  if (rest == 0) return '$whole';
  final divisor = rest.gcd(denominator);
  final fraction = '${rest ~/ divisor}/${denominator ~/ divisor}';
  return whole == 0 ? fraction : '$whole $fraction';
}
