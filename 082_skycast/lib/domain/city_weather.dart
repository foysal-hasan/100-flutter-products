import 'astronomy.dart';
import 'weather.dart';

/// A city's forecast seen from its current local time.
class CityWeather {
  CityWeather(this.city, this.forecast, DateTime now)
    : local = city.localTime(now);

  final City city;
  final Forecast forecast;
  final DateTime local;

  late final Hour now = forecast.hourAt(local);
  late final List<Day> days = forecast.days
      .where(
        (d) => !d.date.isBefore(DateTime(local.year, local.month, local.day)),
      )
      .toList();
  late final Day today = days.isEmpty ? forecast.days.last : days.first;
  late final SunTimes sun = SunTimes.of(city, local);
  late final List<Hour> upcoming = forecast.upcoming(local);

  bool get isNight => !sun.isDaylight(local);

  bool isNightAt(DateTime time) => !SunTimes.of(city, time).isDaylight(time);
}
