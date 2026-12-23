enum UnitSystem { metric, imperial, any }

/// A unit defined by its relation to the category base unit. Most are linear:
/// `base = value * factor + offset`. Inverse units, such as litres per 100 km,
/// use `base = factor / value`.
class Unit {
  const Unit(
    this.symbol,
    this.name,
    this.factor, [
    this.offset = 0,
    this.system = UnitSystem.metric,
    this.aliases = const [],
  ]) : isInverse = false;

  const Unit.us(
    this.symbol,
    this.name,
    this.factor, [
    this.aliases = const [],
    this.offset = 0,
  ]) : system = UnitSystem.imperial,
       isInverse = false;

  const Unit.any(this.symbol, this.name, this.factor, [this.aliases = const []])
    : system = UnitSystem.any,
      offset = 0,
      isInverse = false;

  const Unit.inverse(
    this.symbol,
    this.name,
    this.factor, [
    this.aliases = const [],
  ]) : offset = 0,
       system = UnitSystem.metric,
       isInverse = true;

  final String symbol;
  final String name;
  final double factor;
  final double offset;
  final UnitSystem system;
  final bool isInverse;

  /// Extra words accepted by the search field, in lower case.
  final List<String> aliases;

  double toBase(double value) =>
      isInverse ? factor / value : value * factor + offset;

  double fromBase(double base) =>
      isInverse ? factor / base : (base - offset) / factor;
}

enum UnitCategory {
  length('Length', [
    Unit('m', 'Metre', 1, 0, UnitSystem.metric, ['meter', 'meters']),
    Unit('km', 'Kilometre', 1000, 0, UnitSystem.metric, [
      'kilometer',
      'kilometers',
    ]),
    Unit('cm', 'Centimetre', 0.01, 0, UnitSystem.metric, [
      'centimeter',
      'centimeters',
    ]),
    Unit('mm', 'Millimetre', 0.001, 0, UnitSystem.metric, [
      'millimeter',
      'millimeters',
    ]),
    Unit.us('mi', 'Mile', 1609.344),
    Unit.us('yd', 'Yard', 0.9144),
    Unit.us('ft', 'Foot', 0.3048, ['feet', "'"]),
    Unit.us('in', 'Inch', 0.0254, ['inches', '"']),
    Unit.any('nmi', 'Nautical mile', 1852),
  ]),
  mass('Mass', [
    Unit('kg', 'Kilogram', 1, 0, UnitSystem.metric, ['kilo', 'kilos']),
    Unit('g', 'Gram', 0.001),
    Unit('mg', 'Milligram', 0.000001),
    Unit('t', 'Tonne', 1000),
    Unit.us('lb', 'Pound', 0.45359237, ['lbs']),
    Unit.us('oz', 'Ounce', 0.028349523125),
    Unit.us('st', 'Stone', 6.35029318),
    Unit.us('ton', 'US ton', 907.18474),
  ]),
  temperature('Temperature', [
    Unit('°C', 'Celsius', 1, 0, UnitSystem.metric, ['c', 'centigrade']),
    Unit.us('°F', 'Fahrenheit', 5 / 9, ['f'], -160 / 9),
    Unit('K', 'Kelvin', 1, -273.15, UnitSystem.any),
  ]),
  area('Area', [
    Unit('m²', 'Square metre', 1, 0, UnitSystem.metric, [
      'sqm',
      'square meters',
    ]),
    Unit('km²', 'Square kilometre', 1000000),
    Unit('cm²', 'Square centimetre', 0.0001),
    Unit('ha', 'Hectare', 10000),
    Unit.us('ft²', 'Square foot', 0.09290304, ['sqft', 'square feet']),
    Unit.us('in²', 'Square inch', 0.00064516, ['square inches']),
    Unit.us('ac', 'Acre', 4046.8564224),
    Unit.us('mi²', 'Square mile', 2589988.110336),
  ]),
  volume('Volume', [
    Unit('L', 'Litre', 1, 0, UnitSystem.metric, ['l', 'liter', 'liters']),
    Unit('mL', 'Millilitre', 0.001, 0, UnitSystem.metric, [
      'ml',
      'milliliter',
      'milliliters',
    ]),
    Unit('m³', 'Cubic metre', 1000),
    Unit.us('gal', 'US gallon', 3.785411784, ['gallon', 'gallons']),
    Unit.us('pt', 'US pint', 0.473176473, ['pint', 'pints']),
    Unit.us('cup', 'US cup', 0.2365882365, ['cups']),
    Unit.us('fl oz', 'US fluid ounce', 0.0295735295625, [
      'floz',
      'fluid ounces',
    ]),
    Unit.us('tbsp', 'Tablespoon', 0.01478676478125),
    Unit.us('tsp', 'Teaspoon', 0.00492892159375),
    Unit.us('UK gal', 'UK gallon', 4.54609),
  ]),
  speed('Speed', [
    Unit('km/h', 'Kilometre per hour', 1 / 3.6, 0, UnitSystem.metric, [
      'kmh',
      'kph',
    ]),
    Unit('m/s', 'Metre per second', 1, 0, UnitSystem.metric, ['ms']),
    Unit.us('mph', 'Mile per hour', 0.44704, ['miles per hour']),
    Unit.any('kn', 'Knot', 1852 / 3600),
  ]),
  time('Time', [
    Unit.any('h', 'Hour', 3600, ['hr', 'hrs']),
    Unit.any('min', 'Minute', 60, ['mins']),
    Unit.any('s', 'Second', 1, ['sec', 'secs']),
    Unit.any('ms', 'Millisecond', 0.001),
    Unit.any('d', 'Day', 86400),
    Unit.any('wk', 'Week', 604800),
    Unit.any('yr', 'Year (365 days)', 31536000, ['year', 'years']),
  ]),
  data('Data', [
    Unit.any('MB', 'Megabyte', 1000000),
    Unit.any('MiB', 'Mebibyte', 1048576),
    Unit.any('kB', 'Kilobyte', 1000),
    Unit.any('GB', 'Gigabyte', 1000000000),
    Unit.any('GiB', 'Gibibyte', 1073741824),
    Unit.any('TB', 'Terabyte', 1000000000000),
    Unit.any('B', 'Byte', 1),
    Unit.any('bit', 'Bit', 0.125),
    Unit.any('Mbit', 'Megabit', 125000),
  ]),
  energy('Energy', [
    Unit('kJ', 'Kilojoule', 1000),
    Unit.any('kcal', 'Kilocalorie', 4184, ['calories', 'cal']),
    Unit('J', 'Joule', 1),
    Unit('kWh', 'Kilowatt hour', 3600000),
    Unit.us('BTU', 'British thermal unit', 1055.05585262),
  ]),
  pressure('Pressure', [
    Unit('bar', 'Bar', 100000),
    Unit.us('psi', 'Pound per square inch', 6894.757293168),
    Unit('Pa', 'Pascal', 1),
    Unit('kPa', 'Kilopascal', 1000),
    Unit.any('atm', 'Atmosphere', 101325),
    Unit.any('mmHg', 'Millimetre of mercury', 133.322387415),
  ]),
  power('Power', [
    Unit('kW', 'Kilowatt', 1000),
    Unit.us('hp', 'Horsepower', 745.69987158227022),
    Unit('W', 'Watt', 1),
    Unit('PS', 'Metric horsepower', 735.49875),
    Unit.us('BTU/h', 'BTU per hour', 0.29307107017),
  ]),
  force('Force', [
    Unit('N', 'Newton', 1),
    Unit('kN', 'Kilonewton', 1000),
    Unit.us('lbf', 'Pound-force', 4.4482216152605),
    Unit('kgf', 'Kilogram-force', 9.80665),
  ]),
  angle('Angle', [
    Unit.any('°', 'Degree', 0.017453292519943295, ['deg']),
    Unit.any('rad', 'Radian', 1),
    Unit.any('turn', 'Turn', 6.283185307179586),
    Unit.any('grad', 'Gradian', 0.015707963267948967),
  ]),
  fuel('Fuel use', [
    Unit.inverse('L/100km', 'Litres per 100 km', 100, ['lphk']),
    Unit.us('mpg', 'Miles per US gallon', 0.425143707430272),
    Unit.us('UK mpg', 'Miles per UK gallon', 0.354006189934647),
    Unit.any('km/L', 'Kilometres per litre', 1),
  ]),
  count('Count', [
    Unit.any('pcs', 'Piece', 1, ['pieces', 'pc']),
    Unit.any('pair', 'Pair', 2, ['pairs']),
    Unit.any('dz', 'Dozen', 12, ['dozen', 'dozens']),
    Unit.any('gross', 'Gross', 144),
  ]);

  const UnitCategory(this.label, this.units);

  final String label;
  final List<Unit> units;

  Unit unit(String symbol) =>
      units.firstWhere((u) => u.symbol == symbol, orElse: () => units.first);

  /// Own units need a plain ratio to a known unit.
  bool get acceptsCustom => this != temperature && this != fuel;
}

double convert(double value, Unit from, Unit to) =>
    identical(from, to) ? value : to.fromBase(from.toBase(value));

/// [digits] significant digits without trailing zeros. Values that do not
/// exist, such as the distance on zero fuel, show as a dash.
String formatValue(double value, {int digits = 8, bool isGrouped = false}) {
  if (!value.isFinite) return '-';
  if (value.abs() < 1e-12) return '0';
  final magnitude = value.abs();
  if (magnitude >= 1e12 || magnitude < 1e-6) {
    return value.toStringAsExponential(6).replaceFirst(RegExp(r'\.?0+e'), 'e');
  }
  // Whole parts are never rounded away, whatever the precision.
  final whole = magnitude < 1 ? 1 : magnitude.truncate().toString().length;
  final text = whole >= digits
      ? value.toStringAsFixed(digits >= 8 && whole > 8 ? 2 : 0)
      : value.toStringAsPrecision(digits);
  final trimmed = text.contains('.')
      ? text.replaceFirst(RegExp(r'\.?0+$'), '')
      : text;
  if (!isGrouped) return trimmed;
  return trimmed.replaceFirstMapped(
    RegExp(r'\d+'),
    (m) => m[0]!.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ','),
  );
}
