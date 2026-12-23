import 'package:skycast/core/core.dart';

import 'air.dart';
import 'units.dart';
import 'weather.dart';

enum Hazard {
  storm('Thunderstorms'),
  heat('Extreme heat'),
  frost('Frost'),
  wind('Strong wind'),
  rain('Heavy rain'),
  snow('Snowfall'),
  uv('Very high UV'),
  air('Poor air quality');

  const Hazard(this.label);

  final String label;

  List<String> get precautions => switch (this) {
    storm => [
      'Go indoors when you hear thunder.',
      'Stay away from trees, water and open fields.',
      'Unplug sensitive electronics.',
    ],
    heat => [
      'Drink water often, before you feel thirsty.',
      'Avoid hard exercise between 11:00 and 16:00.',
      'Check on older neighbours.',
    ],
    frost => [
      'Watch for ice on steps and bridges.',
      'Cover tender plants before dusk.',
      'Let taps drip if pipes are exposed.',
    ],
    wind => [
      'Bring in or tie down loose garden furniture.',
      'Keep both hands on the wheel in exposed places.',
      'Avoid walking under trees.',
    ],
    rain => [
      'Allow extra travel time.',
      'Do not drive through flooded roads.',
      'Clear gutters and drains near your home.',
    ],
    snow => [
      'Carry warm layers and a torch when driving.',
      'Check that trains and buses are running.',
      'Clear paths before the snow packs down.',
    ],
    uv => [
      'Use SPF 30 or higher and reapply every two hours.',
      'Wear a hat and sunglasses.',
      'Find shade around midday.',
    ],
    air => [
      'Move hard exercise indoors.',
      'Keep windows closed near busy roads.',
      'People with asthma should carry their inhaler.',
    ],
  };
}

class WeatherAlert extends Equatable {
  const WeatherAlert({
    required this.cityId,
    required this.hazard,
    required this.isSevere,
    required this.from,
    required this.to,
    required this.peak,
  });

  final String cityId;
  final Hazard hazard;
  final bool isSevere;
  final DateTime from;

  /// Exclusive end.
  final DateTime to;

  /// Most extreme value in the hazard's metric unit.
  final double peak;

  String get id =>
      '$cityId-${hazard.name}-${from.year}-${from.month}-${from.day}';

  String describe(Units units) => switch (hazard) {
    Hazard.storm => 'Lightning and heavy bursts of rain',
    Hazard.heat => 'Feels like up to ${units.temperature(peak)}',
    Hazard.frost => 'Down to ${units.temperature(peak)}',
    Hazard.wind => 'Up to ${units.speed(peak)}',
    Hazard.rain => 'Around ${units.rain(peak)} in a day',
    Hazard.snow => 'Around ${units.rain(peak)} of melted snow',
    Hazard.uv => 'UV index up to ${peak.round()}',
    Hazard.air => 'Air quality index ${peak.round()}',
  };

  @override
  List<Object?> get props => [cityId, hazard, isSevere, from, to, peak];
}

/// Hazards in the next [days] days, severe ones first, then soonest first. Each
/// hazard is reported once, for its first occurrence.
List<WeatherAlert> findAlerts(
  Forecast forecast,
  DateTime local, {
  int days = 3,
}) {
  final alerts = <WeatherAlert>[];

  void scan(
    Hazard hazard,
    double Function(Hour h) value,
    bool Function(double v) isHazard,
    bool Function(double v) isSevere, {
    bool lowest = false,
  }) {
    final hours = forecast.upcoming(local, count: days * 24);
    final start = hours.indexWhere((h) => isHazard(value(h)));
    if (start < 0) return;
    final span = hours.skip(start).takeWhile((h) => isHazard(value(h)));
    final peak = span
        .map(value)
        .reduce((a, b) => (lowest ? a < b : a > b) ? a : b);
    final last = span.last.time;
    alerts.add(
      WeatherAlert(
        cityId: forecast.id,
        hazard: hazard,
        isSevere: isSevere(peak),
        from: span.first.time,
        to: DateTime(last.year, last.month, last.day, last.hour + 1),
        peak: peak,
      ),
    );
  }

  scan(
    Hazard.storm,
    (h) => h.sky == Sky.storm ? 1 : 0,
    (v) => v > 0,
    (_) => true,
  );
  scan(Hazard.heat, (h) => h.feelsLike, (v) => v >= 35, (v) => v >= 41);
  scan(
    Hazard.frost,
    (h) => h.celsius,
    (v) => v <= 0,
    (v) => v <= -12,
    lowest: true,
  );
  scan(Hazard.wind, (h) => h.windKmh, (v) => v >= 50, (v) => v >= 75);
  scan(Hazard.uv, (h) => h.uv.toDouble(), (v) => v >= 8, (v) => v >= 11);

  for (final day
      in forecast.days
          .where((d) => !d.date.isBefore(local.dateOnly))
          .take(days)) {
    if (day.rainMm < 15) continue;
    final wet = day.hours.where((h) => h.rainMm > 0);
    final isSnow = day.sky == Sky.snow;
    final last = wet.last.time;
    if (!last.isAfter(local)) continue;
    alerts.add(
      WeatherAlert(
        cityId: forecast.id,
        hazard: isSnow ? Hazard.snow : Hazard.rain,
        isSevere: day.rainMm >= 40,
        from: wet.first.time,
        to: DateTime(last.year, last.month, last.day, last.hour + 1),
        peak: day.rainMm,
      ),
    );
    break;
  }

  final index = airQualityIndex(forecast.air);
  if (index > 100) {
    alerts.add(
      WeatherAlert(
        cityId: forecast.id,
        hazard: Hazard.air,
        isSevere: index > 150,
        from: local.dateOnly,
        to: DateTime(local.year, local.month, local.day + 1),
        peak: index.toDouble(),
      ),
    );
  }
  return alerts..sort((a, b) {
    if (a.isSevere != b.isSevere) return a.isSevere ? -1 : 1;
    return a.from.compareTo(b.from);
  });
}

/// A condition the user asked to hear about.
class WatchRule extends Entity {
  const WatchRule({
    required this.id,
    required this.cityId,
    required this.metric,
    required this.isAbove,
    required this.threshold,
    this.isPaused = false,
  });

  @override
  final String id;
  final String cityId;
  final Metric metric;
  final bool isAbove;

  /// In metric units, whatever the display unit.
  final double threshold;
  final bool isPaused;

  /// First hour at or after [local] that meets the rule.
  Hour? nextMatch(Forecast forecast, DateTime local) {
    if (isPaused) return null;
    return forecast.upcoming(local, count: forecast.hours.length).where((h) {
      final value = metricValue(h, metric);
      return isAbove ? value > threshold : value < threshold;
    }).firstOrNull;
  }

  WatchRule copyWith({bool? isPaused}) => WatchRule(
    id: id,
    cityId: cityId,
    metric: metric,
    isAbove: isAbove,
    threshold: threshold,
    isPaused: isPaused ?? this.isPaused,
  );

  @override
  List<Object?> get props => [id, cityId, metric, isAbove, threshold, isPaused];
}

double metricValue(Hour h, Metric metric) => switch (metric) {
  Metric.temperature => h.celsius,
  Metric.feelsLike => h.feelsLike,
  Metric.rainChance => h.rainChance.toDouble(),
  Metric.rain => h.rainMm,
  Metric.wind => h.windKmh,
  Metric.humidity => h.humidity.toDouble(),
  Metric.uv => h.uv.toDouble(),
};

String formatMetric(double value, Metric metric, Units units) =>
    switch (metric) {
      Metric.temperature || Metric.feelsLike => units.temperature(value),
      Metric.rainChance || Metric.humidity => '${value.round()}%',
      Metric.rain => units.rain(value),
      Metric.wind => units.speed(value),
      Metric.uv => '${value.round()}',
    };
