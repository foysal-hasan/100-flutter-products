import 'package:flutter_test/flutter_test.dart';
import 'package:skycast/domain/activity.dart';
import 'package:skycast/domain/air.dart';
import 'package:skycast/domain/alerts.dart';
import 'package:skycast/domain/astronomy.dart';
import 'package:skycast/domain/trip.dart';
import 'package:skycast/domain/units.dart';
import 'package:skycast/domain/weather.dart';

const london = City(
  id: 'l',
  name: 'London',
  country: 'UK',
  latitude: 51.5,
  longitude: -0.13,
  offsetMinutes: 0,
);

const cleanAir = AirQuality(
  pm25: 5,
  pm10: 9,
  ozone: 40,
  nitrogen: 9,
  pollen: 1,
);

Forecast forecastOf(Hour Function(DateTime t) build, {int days = 3}) =>
    Forecast(
      id: 'l',
      air: cleanAir,
      hours: [
        for (var h = 0; h < days * 24; h++) build(DateTime(2026, 6, 1, h)),
      ],
    );

Hour mild(DateTime t) => Hour(time: t, celsius: 18, sky: Sky.sunny, windKmh: 8);

void main() {
  final morning = DateTime(2026, 6, 1, 8, 30);

  test('feels like uses wind chill, heat index or the air itself', () {
    expect(feelsLikeCelsius(0, 30, 50), closeTo(-6.5, 0.5));
    expect(feelsLikeCelsius(32, 5, 75), closeTo(41, 1.5));
    expect(feelsLikeCelsius(18, 40, 90), 18);
  });

  test('local time crosses midnight with the city offset', () {
    const auckland = City(
      id: 'a',
      name: 'Auckland',
      country: 'NZ',
      latitude: -36,
      longitude: 174,
      offsetMinutes: 720,
    );
    expect(
      auckland.localTime(DateTime.utc(2026, 6, 1, 15)),
      DateTime(2026, 6, 2, 3),
    );
  });

  test('days group hours and pick the most significant sky', () {
    final forecast = forecastOf(
      (t) => Hour(
        time: t,
        celsius: t.hour.toDouble(),
        sky: t.day == 2 && t.hour == 16 ? Sky.storm : Sky.sunny,
      ),
    );
    expect(forecast.days, hasLength(3));
    expect(forecast.days.first.low, 0);
    expect(forecast.days.first.high, 23);
    expect(forecast.days[0].sky, Sky.sunny);
    expect(forecast.days[1].sky, Sky.storm);
    expect(forecast.hourAt(morning).time.hour, 8);
  });

  test('rain summary names the start and the end', () {
    Hour rainAt(DateTime t, int from, int to) => Hour(
      time: t,
      celsius: 12,
      sky: Sky.rain,
      rainMm: t.hour >= from && t.hour < to ? 1 : 0,
    );
    List<Hour> hours(int from, int to) =>
        forecastOf((t) => rainAt(t, from, to)).upcoming(morning);
    expect(rainSummary(hours(11, 14)), 'Rain from 11:00');
    expect(rainSummary(hours(7, 10)), 'Rain until 10:00');
    expect(rainSummary(hours(0, 0)), 'Dry for the next 12 hours');
  });

  group('sun and moon', () {
    test('London solstice', () {
      final sun = SunTimes.of(london, DateTime(2026, 6, 21));
      expect(sun.sunrise, closeTo(3 * 60 + 43, 6));
      expect(sun.sunset, closeTo(20 * 60 + 21, 6));
    });

    test('polar night has no daylight', () {
      const tromso = City(
        id: 't',
        name: 'Tromso',
        country: 'Norway',
        latitude: 69.6,
        longitude: 18.9,
        offsetMinutes: 60,
      );
      final sun = SunTimes.of(tromso, DateTime(2026, 12, 21));
      expect(sun.isPolarNight, isTrue);
      expect(sun.isDaylight(DateTime(2026, 12, 21, 12)), isFalse);
      expect(
        SunTimes.of(tromso, DateTime(2026, 6, 21)).dayLength,
        const Duration(hours: 24),
      );
    });

    test('known full and new moons', () {
      expect(MoonPhase.on(DateTime(2024, 4, 8)).name, 'New moon');
      expect(MoonPhase.on(DateTime(2024, 4, 23)).name, 'Full moon');
    });
  });

  group('alerts', () {
    test('frost is reported with its coldest hour and exact span', () {
      final forecast = forecastOf(
        (t) => Hour(
          time: t,
          celsius: t.day == 2 && t.hour < 4 ? -2.0 - t.hour : 6,
          sky: Sky.sunny,
        ),
      );
      final alert = findAlerts(forecast, morning).single;
      expect(alert.hazard, Hazard.frost);
      expect(alert.from, DateTime(2026, 6, 2));
      expect(alert.to, DateTime(2026, 6, 2, 4));
      expect(alert.peak, -5);
      expect(findAlerts(forecast, morning, days: 0), isEmpty);
    });

    test('severe hazards come first', () {
      final forecast = forecastOf(
        (t) => Hour(
          time: t,
          celsius: 20,
          sky: t.day == 3 && t.hour == 1 ? Sky.storm : Sky.cloudy,
          windKmh: t.day == 1 && t.hour == 12 ? 55 : 10,
        ),
      );
      expect(findAlerts(forecast, morning).map((a) => a.hazard), [
        Hazard.storm,
        Hazard.wind,
      ]);
    });

    test('a watch ignores hours that have passed', () {
      final forecast = forecastOf(
        (t) => Hour(time: t, celsius: t.hour == 6 ? 2 : 15, sky: Sky.sunny),
      );
      const rule = WatchRule(
        id: 'r',
        cityId: 'l',
        metric: Metric.temperature,
        isAbove: false,
        threshold: 3,
      );
      expect(rule.nextMatch(forecast, morning)?.time, DateTime(2026, 6, 2, 6));
      expect(
        rule.copyWith(isPaused: true).nextMatch(forecast, morning),
        isNull,
      );
    });
  });

  group('activities', () {
    const run = Activity(
      id: 'r',
      name: 'Run',
      icon: ActivityIcon.run,
      minCelsius: 5,
      maxCelsius: 22,
      maxWindKmh: 25,
      maxRainChance: 20,
      hours: 2,
    );

    test('perfect hours score 100, darkness and storms score 0', () {
      final sun = SunTimes.of(london, morning);
      expect(run.score(mild(morning), sun), 100);
      expect(run.score(mild(DateTime(2026, 6, 1, 1)), sun), 0);
      expect(
        run.score(Hour(time: morning, celsius: 18, sky: Sky.storm), sun),
        0,
      );
      expect(
        run.score(
          Hour(time: morning, celsius: 18, sky: Sky.sunny, windKmh: 35),
          sun,
        ),
        70,
      );
    });

    test('a window must fit entirely and is judged by its worst hour', () {
      final forecast = forecastOf(
        (t) => Hour(
          time: t,
          celsius: 18,
          sky: Sky.cloudy,
          rainChance: t.hour == 12 || t.hour == 13 ? 0 : 60,
        ),
        days: 1,
      );
      final windows = bestWindows(run, forecast, london, morning);
      expect(windows.single.start.hour, 12);
      expect(windows.single.end.hour, 14);
      expect(windows.single.score, 100);
      expect(
        bestWindows(run, forecast, london, DateTime(2026, 6, 1, 23)),
        isEmpty,
      );
    });
  });

  group('trips', () {
    final trip = Trip(
      id: 't',
      name: 'Trip',
      cityId: 'l',
      start: DateTime(2026, 6, 2),
      end: DateTime(2026, 6, 5),
    );

    test('covers only forecast days inside the trip', () {
      expect(trip.nights, 3);
      expect(trip.covered(forecastOf(mild)), hasLength(2));
      expect(trip.covered(null), isEmpty);
      expect(trip.isPast(DateTime(2026, 6, 5, 23)), isFalse);
      expect(trip.isPast(DateTime(2026, 6, 6)), isTrue);
    });

    test('packing follows the forecast', () {
      final cold = forecastOf(
        (t) => Hour(time: t, celsius: -3, sky: Sky.snow, rainMm: 1),
      );
      final names = packingList(cold.days).map((i) => i.name);
      expect(names, containsAll(['Waterproof boots', 'Hat and gloves']));
      expect(names, isNot(contains('Rain jacket')));
      expect(packingList(const []), isEmpty);
    });

    test('dates are validated', () {
      expect(tripError('A', trip.end, trip.start), isNotNull);
      expect(tripError('A', trip.start, trip.start), isNull);
      expect(tripError(' ', trip.start, trip.end), isNotNull);
    });
  });

  test('day names stay unambiguous beyond a week', () {
    final monday = DateTime(2026, 6);
    expect(dayName(DateTime(2026, 6, 1, 23), monday), 'Today');
    expect(dayName(DateTime(2026, 6, 7), monday), 'Sunday');
    expect(dayName(DateTime(2026, 6, 8), monday), 'Mon, 8 Jun');
  });

  test('air index follows the breakpoints', () {
    expect(airQualityIndex(cleanAir), 21);
    expect(
      AirBand.of(
        airQualityIndex(
          const AirQuality(
            pm25: 60,
            pm10: 80,
            ozone: 0,
            nitrogen: 0,
            pollen: 0,
          ),
        ),
      ),
      AirBand.unhealthy,
    );
    expect(AirBand.of(100), AirBand.moderate);
    expect(AirBand.of(101), AirBand.sensitive);
  });

  test('reordering returns only the places that moved', () {
    City at(String id, int position) => City(
      id: id,
      name: id,
      country: '',
      latitude: 0,
      longitude: 0,
      offsetMinutes: 0,
      isSaved: true,
      position: position,
    );
    final moved = reorderCities([at('a', 0), at('b', 1), at('c', 2)], 1, 0);
    expect(moved.map((c) => (c.id, c.position)), [('b', 0), ('a', 1)]);
  });
}
