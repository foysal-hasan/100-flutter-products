import 'dart:math' as math;

import 'package:skycast/core/core.dart';

/// Typical December weather used to generate sample forecasts.
class Climate {
  const Climate(
    this.mean,
    this.swing,
    this.humidity,
    this.peakUv,
    this.wind,
    this.skies, {
    required this.pm25,
  });

  final double mean;

  /// Half the difference between afternoon and night.
  final double swing;
  final int humidity;
  final int peakUv;
  final double wind;

  /// Daily pattern, repeated through the forecast.
  final List<String> skies;
  final double pm25;
}

const forecastDays = 10;

double _round(double value) => (value * 10).roundToDouble() / 10;

/// Ten days of hourly values from the city's local midnight.
Json generateForecast({
  required String id,
  required int seed,
  required Climate climate,
  required int offsetMinutes,
}) {
  final random = math.Random(seed * 977);
  final local = DateTime.now().toUtc().add(Duration(minutes: offsetMinutes));
  return {
    'id': id,
    'hours': [
      for (var day = 0; day < forecastDays; day++)
        ..._day(
          DateTime(local.year, local.month, local.day + day),
          climate,
          climate.skies[day % climate.skies.length],
          random,
        ),
    ],
    'air': {
      'pm25': climate.pm25,
      'pm10': _round(climate.pm25 * 1.7),
      'ozone': 38 + random.nextInt(50),
      'nitrogen': 8 + random.nextInt(35),
      'pollen': random.nextInt(4),
    },
  };
}

List<Json> _day(
  DateTime date,
  Climate climate,
  String sky,
  math.Random random,
) {
  final isWetDay = sky == 'rain' || sky == 'storm' || sky == 'snow';
  final wetStart = 6 + random.nextInt(9);
  final wetLength = 5 + random.nextInt(7);
  final drift = random.nextDouble() * 4 - 2;
  final breeze = 0.75 + random.nextDouble() * 0.6;
  final pressure = (isWetDay ? 1002 : 1018) + random.nextInt(6);
  return [
    for (var hour = 0; hour < 24; hour++)
      () {
        final isWet =
            isWetDay && hour >= wetStart && hour < wetStart + wetLength;
        final storm = sky == 'storm' && isWet && (hour - wetStart) % 4 < 2;
        final now = switch (sky) {
          'storm' => storm ? 'storm' : (isWet ? 'rain' : 'cloudy'),
          'rain' || 'snow' => isWet ? sky : 'cloudy',
          'fog' => hour < 11 ? 'fog' : 'cloudy',
          'partly' => (hour ~/ 4).isEven ? 'partly' : 'sunny',
          _ => sky,
        };
        final warmth = math.cos((hour - 15) / 24 * 2 * math.pi);
        final cloudFactor = switch (now) {
          'sunny' => 1.0,
          'partly' => 0.85,
          _ => 0.4,
        };
        final sun = math.max(0, math.sin((hour - 6) / 12 * math.pi));
        final amount = !isWet
            ? 0.0
            : storm
            ? 2.5 + random.nextDouble() * 3.5
            : 0.4 + random.nextDouble() * 1.8;
        return {
          'time': DateTime(
            date.year,
            date.month,
            date.day,
            hour,
          ).toIso8601String(),
          'celsius': _round(
            climate.mean + drift + climate.swing * warmth - (isWet ? 1.5 : 0),
          ),
          'sky': now,
          'rainChance': isWet
              ? 65 + random.nextInt(31)
              : isWetDay
              ? 15 + random.nextInt(25)
              : random.nextInt(12),
          'rainMm': _round(amount),
          'windKmh': _round(
            climate.wind *
                breeze *
                (0.85 + 0.25 * warmth + random.nextDouble() * 0.2) *
                (storm ? 1.6 : 1),
          ),
          'humidity': (climate.humidity - 12 * warmth + (isWet ? 8 : 0))
              .round()
              .clamp(15, 99),
          'uv': (climate.peakUv * sun * cloudFactor).round(),
          'pressure': pressure + (hour ~/ 8),
          'visibilityKm': now == 'fog'
              ? 0.8
              : isWet
              ? 5.5
              : 10 + random.nextInt(12),
        };
      }(),
  ];
}
