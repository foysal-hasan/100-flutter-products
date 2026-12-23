import 'package:skycast/core/core.dart';

import '../domain/activity.dart';
import '../domain/alerts.dart';
import '../domain/trip.dart';
import '../domain/units.dart';
import '../domain/weather.dart';

double _double(Object? value) => (value! as num).toDouble();
int _int(Object? value) => (value! as num).toInt();

RestRepository<City> cityRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/cities',
  fromJson: (j) => City(
    id: j['id'] as String,
    name: j['name'] as String,
    country: j['country'] as String,
    latitude: _double(j['latitude']),
    longitude: _double(j['longitude']),
    offsetMinutes: _int(j['offsetMinutes']),
    isSaved: j['isSaved'] as bool,
    position: _int(j['position']),
  ),
  toJson: (c) => {
    'id': c.id,
    'name': c.name,
    'country': c.country,
    'latitude': c.latitude,
    'longitude': c.longitude,
    'offsetMinutes': c.offsetMinutes,
    'isSaved': c.isSaved,
    'position': c.position,
  },
);

RestRepository<Forecast> forecastRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/forecasts',
  fromJson: (j) => Forecast(
    id: j['id'] as String,
    hours: [
      for (final h in (j['hours'] as List<dynamic>).cast<Json>())
        Hour(
          time: DateTime.parse(h['time'] as String),
          celsius: _double(h['celsius']),
          sky: Sky.values.byName(h['sky'] as String),
          rainChance: _int(h['rainChance']),
          rainMm: _double(h['rainMm']),
          windKmh: _double(h['windKmh']),
          humidity: _int(h['humidity']),
          uv: _int(h['uv']),
          pressure: _int(h['pressure']),
          visibilityKm: _double(h['visibilityKm']),
        ),
    ],
    air: _air(j['air'] as Json),
  ),
  // Forecasts are read-only.
  toJson: (f) => {'id': f.id},
);

AirQuality _air(Json j) => AirQuality(
  pm25: _double(j['pm25']),
  pm10: _double(j['pm10']),
  ozone: _double(j['ozone']),
  nitrogen: _double(j['nitrogen']),
  pollen: _int(j['pollen']),
);

RestRepository<WatchRule> ruleRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/rules',
  fromJson: (j) => WatchRule(
    id: j['id'] as String,
    cityId: j['cityId'] as String,
    metric: Metric.values.byName(j['metric'] as String),
    isAbove: j['isAbove'] as bool,
    threshold: _double(j['threshold']),
    isPaused: j['isPaused'] as bool,
  ),
  toJson: (r) => {
    'id': r.id,
    'cityId': r.cityId,
    'metric': r.metric.name,
    'isAbove': r.isAbove,
    'threshold': r.threshold,
    'isPaused': r.isPaused,
  },
);

RestRepository<Activity> activityRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/activities',
  fromJson: (j) => Activity(
    id: j['id'] as String,
    name: j['name'] as String,
    icon: ActivityIcon.values.byName(j['icon'] as String),
    minCelsius: _int(j['minCelsius']),
    maxCelsius: _int(j['maxCelsius']),
    maxWindKmh: _int(j['maxWindKmh']),
    maxRainChance: _int(j['maxRainChance']),
    hours: _int(j['hours']),
    light: Light.values.byName(j['light'] as String),
  ),
  toJson: (a) => {
    'id': a.id,
    'name': a.name,
    'icon': a.icon.name,
    'minCelsius': a.minCelsius,
    'maxCelsius': a.maxCelsius,
    'maxWindKmh': a.maxWindKmh,
    'maxRainChance': a.maxRainChance,
    'hours': a.hours,
    'light': a.light.name,
  },
);

RestRepository<Trip> tripRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/trips',
  fromJson: (j) => Trip(
    id: j['id'] as String,
    name: j['name'] as String,
    cityId: j['cityId'] as String,
    start: DateTime.parse(j['start'] as String),
    end: DateTime.parse(j['end'] as String),
    packed: (j['packed'] as List<dynamic>).cast<String>().toSet(),
    extras: (j['extras'] as List<dynamic>).cast<String>(),
  ),
  toJson: (t) => {
    'id': t.id,
    'name': t.name,
    'cityId': t.cityId,
    'start': t.start.toIso8601String(),
    'end': t.end.toIso8601String(),
    'packed': t.packed.toList(),
    'extras': t.extras,
  },
);
