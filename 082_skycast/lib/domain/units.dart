import 'package:skycast/core/core.dart';

enum WindUnit {
  kmh('km/h', 1),
  mph('mph', 1.609344),
  ms('m/s', 3.6);

  const WindUnit(this.label, this.kmhPerUnit);

  final String label;
  final double kmhPerUnit;
}

class Units extends Equatable {
  const Units({
    this.fahrenheit = false,
    this.wind = WindUnit.kmh,
    this.inches = false,
    this.twelveHour = false,
  });

  final bool fahrenheit;
  final WindUnit wind;
  final bool inches;
  final bool twelveHour;

  double convertTemperature(double celsius) =>
      fahrenheit ? celsius * 9 / 5 + 32 : celsius;

  /// Avoids "-0".
  String temperature(double celsius) {
    final value = convertTemperature(celsius).round();
    return '${value == 0 ? 0 : value}°';
  }

  String speed(double kmh) =>
      '${(kmh / wind.kmhPerUnit).round()} ${wind.label}';

  String rain(double mm) =>
      inches ? '${(mm / 25.4).toStringAsFixed(2)} in' : '${_short(mm)} mm';

  static String _short(double mm) =>
      mm >= 10 ? '${mm.round()}' : mm.toStringAsFixed(1);

  String time(DateTime t) =>
      twelveHour ? Fmt.pattern('h:mm a', t) : Fmt.time(t);

  String hour(DateTime t) =>
      twelveHour ? Fmt.pattern('h a', t) : Fmt.pattern('HH:00', t);

  Units copyWith({
    bool? fahrenheit,
    WindUnit? wind,
    bool? inches,
    bool? twelveHour,
  }) => Units(
    fahrenheit: fahrenheit ?? this.fahrenheit,
    wind: wind ?? this.wind,
    inches: inches ?? this.inches,
    twelveHour: twelveHour ?? this.twelveHour,
  );

  @override
  List<Object?> get props => [fahrenheit, wind, inches, twelveHour];
}

/// "Today", "Tomorrow", a weekday within the week, or a full date after that so
/// next Friday is never mistaken for this one.
String dayName(DateTime day, DateTime today) {
  final ahead = DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
  return switch (ahead) {
    0 => 'Today',
    1 => 'Tomorrow',
    > 1 && < 7 => Fmt.pattern('EEEE', day),
    _ => Fmt.weekday(day),
  };
}

/// Quantities that can be charted and watched.
enum Metric {
  temperature('Temperature', -40, 50),
  feelsLike('Feels like', -40, 50),
  rainChance('Chance of rain', 0, 100),
  rain('Rain', 0, 50),
  wind('Wind', 0, 150),
  humidity('Humidity', 0, 100),
  uv('UV index', 0, 12);

  const Metric(this.label, this.min, this.max);

  final String label;

  /// Range of thresholds a rule may use, in metric units.
  final int min;
  final int max;
}
