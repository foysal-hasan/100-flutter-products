import 'dart:math' as math;

import 'package:skycast/core/core.dart';

enum Sky {
  sunny('Sunny'),
  partly('Partly cloudy'),
  cloudy('Cloudy'),
  fog('Fog'),
  rain('Rain'),
  storm('Thunderstorm'),
  snow('Snow');

  const Sky(this.label);

  final String label;

  bool get isWet => this == rain || this == storm || this == snow;

  /// "Sunny" after dark reads as clear.
  String labelAt({required bool isNight}) =>
      this == sunny && isNight ? 'Clear' : label;
}

/// A place with its fixed offset from UTC.
class City extends Entity {
  const City({
    required this.id,
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.offsetMinutes,
    this.isSaved = false,
    this.position = 0,
  });

  @override
  final String id;
  final String name;
  final String country;
  final double latitude;
  final double longitude;
  final int offsetMinutes;
  final bool isSaved;

  /// Order among saved cities.
  final int position;

  /// Wall-clock time in the city, as a zone-less value.
  DateTime localTime(DateTime now) {
    final t = now.toUtc().add(Duration(minutes: offsetMinutes));
    return DateTime(t.year, t.month, t.day, t.hour, t.minute, t.second);
  }

  City copyWith({bool? isSaved, int? position}) => City(
    id: id,
    name: name,
    country: country,
    latitude: latitude,
    longitude: longitude,
    offsetMinutes: offsetMinutes,
    isSaved: isSaved ?? this.isSaved,
    position: position ?? this.position,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    country,
    latitude,
    longitude,
    offsetMinutes,
    isSaved,
    position,
  ];
}

List<City> savedCities(Iterable<City> cities) =>
    cities.where((c) => c.isSaved).toList()
      ..sort((a, b) => a.position.compareTo(b.position));

/// The selected saved city, else the first saved one.
City? activeCity(List<City> cities, String? selectedId) {
  final saved = savedCities(cities);
  for (final city in saved) {
    if (city.id == selectedId) return city;
  }
  return saved.firstOrNull;
}

/// Saved cities whose position changes when one moves from [from] to [to].
List<City> reorderCities(List<City> saved, int from, int to) {
  final next = [...saved];
  next.insert(to, next.removeAt(from));
  return [
    for (final (i, city) in next.indexed)
      if (city.position != i) city.copyWith(position: i),
  ];
}

class Hour extends Equatable {
  const Hour({
    required this.time,
    required this.celsius,
    required this.sky,
    this.rainChance = 0,
    this.rainMm = 0,
    this.windKmh = 0,
    this.humidity = 50,
    this.uv = 0,
    this.pressure = 1013,
    this.visibilityKm = 10,
  });

  /// Local time in the city.
  final DateTime time;
  final double celsius;
  final Sky sky;
  final int rainChance;
  final double rainMm;
  final double windKmh;
  final int humidity;
  final int uv;
  final int pressure;
  final double visibilityKm;

  double get feelsLike => feelsLikeCelsius(celsius, windKmh, humidity);

  @override
  List<Object?> get props => [
    time,
    celsius,
    sky,
    rainChance,
    rainMm,
    windKmh,
    humidity,
    uv,
    pressure,
    visibilityKm,
  ];
}

/// Wind chill below 10 degrees, heat index above 27, otherwise the air
/// temperature.
double feelsLikeCelsius(double celsius, double windKmh, int humidity) {
  if (celsius <= 10 && windKmh > 4.8) {
    final wind = math.pow(windKmh, 0.16);
    return 13.12 + 0.6215 * celsius - 11.37 * wind + 0.3965 * celsius * wind;
  }
  if (celsius >= 27 && humidity >= 40) {
    final t = celsius * 9 / 5 + 32;
    final h = humidity.toDouble();
    final index =
        -42.379 +
        2.04901523 * t +
        10.14333127 * h -
        0.22475541 * t * h -
        0.00683783 * t * t -
        0.05481717 * h * h +
        0.00122874 * t * t * h +
        0.00085282 * t * h * h -
        0.00000199 * t * t * h * h;
    return math.max(celsius, (index - 32) * 5 / 9);
  }
  return celsius;
}

/// Aggregates of the hours in one calendar day.
class Day {
  const Day(this.hours);

  final List<Hour> hours;

  DateTime get date => hours.first.time.dateOnly;
  double get low => hours.map((h) => h.celsius).reduce(math.min);
  double get high => hours.map((h) => h.celsius).reduce(math.max);
  double get rainMm => hours.fold(0, (sum, h) => sum + h.rainMm);
  int get rainChance => hours.map((h) => h.rainChance).reduce(math.max);
  double get windKmh => hours.map((h) => h.windKmh).reduce(math.max);
  int get uv => hours.map((h) => h.uv).reduce(math.max);

  /// The most significant weather: storms and snow win, then lasting rain,
  /// then the most common daytime sky.
  Sky get sky {
    int count(Sky sky) => hours.where((h) => h.sky == sky).length;
    if (count(Sky.storm) > 0) return Sky.storm;
    if (count(Sky.snow) >= 2) return Sky.snow;
    if (count(Sky.rain) >= 3) return Sky.rain;
    final daytime = hours.where((h) => h.time.hour >= 7 && h.time.hour <= 19);
    final counts = <Sky, int>{};
    for (final hour in daytime.isEmpty ? hours : daytime) {
      counts[hour.sky] = (counts[hour.sky] ?? 0) + 1;
    }
    return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }
}

class AirQuality extends Equatable {
  const AirQuality({
    required this.pm25,
    required this.pm10,
    required this.ozone,
    required this.nitrogen,
    required this.pollen,
  });

  /// Micrograms per cubic metre.
  final double pm25;
  final double pm10;
  final double ozone;
  final double nitrogen;

  /// 0 none to 4 very high.
  final int pollen;

  @override
  List<Object?> get props => [pm25, pm10, ozone, nitrogen, pollen];
}

/// Forecast of the city with the same id, hour by hour from local midnight.
class Forecast extends Entity {
  const Forecast({required this.id, required this.hours, required this.air});

  @override
  final String id;
  final List<Hour> hours;
  final AirQuality air;

  List<Day> get days {
    final byDate = <DateTime, List<Hour>>{};
    for (final hour in hours) {
      byDate.putIfAbsent(hour.time.dateOnly, () => []).add(hour);
    }
    return [for (final hours in byDate.values) Day(hours)];
  }

  Day? dayOf(DateTime date) =>
      days.where((d) => d.date.isSameDay(date)).firstOrNull;

  /// The hour containing [local], clamped to the forecast.
  Hour hourAt(DateTime local) =>
      hours.lastWhere((h) => !h.time.isAfter(local), orElse: () => hours.first);

  /// Up to [count] hours starting with the current one.
  List<Hour> upcoming(DateTime local, {int count = 24}) {
    final start = hours.indexOf(hourAt(local));
    return hours.skip(start).take(count).toList();
  }

  @override
  List<Object?> get props => [id, hours, air];
}

/// Says when rain starts or stops within the next 12 hours.
String rainSummary(List<Hour> upcoming) {
  final hours = upcoming.take(12).toList();
  bool isWet(Hour h) => h.rainMm >= 0.1 || h.rainChance >= 60;
  if (hours.isEmpty) return 'No forecast available';
  final noun = hours.any((h) => h.sky == Sky.snow && isWet(h))
      ? 'Snow'
      : 'Rain';
  if (isWet(hours.first)) {
    final dry = hours.where((h) => !isWet(h)).firstOrNull;
    return dry == null
        ? '$noun for the next 12 hours'
        : '$noun until ${Fmt.time(dry.time)}';
  }
  final wet = hours.where(isWet).firstOrNull;
  return wet == null
      ? 'Dry for the next 12 hours'
      : '$noun from ${Fmt.time(wet.time)}';
}

String advice(Hour now, Day today) => switch (today.sky) {
  Sky.storm => 'Thunderstorms are possible. Plan to be indoors.',
  Sky.snow => 'Dress warmly and allow extra travel time.',
  Sky.rain => 'Take a rain jacket or umbrella with you.',
  _ when now.feelsLike >= 33 => 'Drink often and rest in the shade.',
  _ when today.uv >= 6 => 'Wear sunscreen around midday.',
  _ when today.windKmh >= 40 => 'A windy day. Bring an extra layer.',
  _ when now.feelsLike <= 3 => 'Cold out. Hat and gloves help.',
  _ => 'Comfortable conditions to be outside.',
};
