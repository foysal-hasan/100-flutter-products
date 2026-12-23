import 'dart:math' as math;

import 'weather.dart';

/// Concentration and index breakpoints (US EPA scale).
const _pm25 = [
  (12.0, 50),
  (35.4, 100),
  (55.4, 150),
  (150.4, 200),
  (250.4, 300),
];
const _pm10 = [
  (54.0, 50),
  (154.0, 100),
  (254.0, 150),
  (354.0, 200),
  (424.0, 300),
];

int _index(double value, List<(double, int)> scale) {
  var fromValue = 0.0;
  var fromIndex = 0;
  for (final (toValue, toIndex) in scale) {
    if (value <= toValue) {
      final ratio = (value - fromValue) / (toValue - fromValue);
      return (fromIndex + ratio * (toIndex - fromIndex)).round();
    }
    fromValue = toValue;
    fromIndex = toIndex;
  }
  return 301;
}

/// The worst particle index decides, as on public scales.
int airQualityIndex(AirQuality air) =>
    math.max(_index(air.pm25, _pm25), _index(air.pm10, _pm10));

enum AirBand {
  good('Good', 50, 'Air is clean. Enjoy your time outside.'),
  moderate(
    'Moderate',
    100,
    'Fine for most people. Very sensitive people may notice it.',
  ),
  sensitive(
    'Unhealthy for some',
    150,
    'Children, older people and anyone with asthma should take it easy.',
  ),
  unhealthy('Unhealthy', 200, 'Everyone should cut back on hard exercise.'),
  hazardous('Very unhealthy', 500, 'Stay indoors and close the windows.');

  const AirBand(this.label, this.max, this.advice);

  final String label;
  final int max;
  final String advice;

  static AirBand of(int index) =>
      values.firstWhere((band) => index <= band.max, orElse: () => hazardous);
}

String pollenLabel(int level) =>
    const ['None', 'Low', 'Moderate', 'High', 'Very high'][level.clamp(0, 4)];
