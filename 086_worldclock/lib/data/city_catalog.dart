import '../domain/city.dart';
import 'cities_americas.dart';
import 'cities_east.dart';
import 'cities_europe.dart';

/// Every city that can be added to the clock list. London leads because it is
/// the fallback for unknown ids.
const cityCatalog = [
  ...europeanAndAfricanCities,
  ...americanCities,
  ...asianAndPacificCities,
];

/// Catalogue entry for [id]. Unknown ids fall back to the first city, so stale
/// references never crash a screen.
City catalogCity(String id) => cityCatalog.firstWhere(
  (city) => city.id == id,
  orElse: () => cityCatalog.first,
);

/// Best catalogue match for the device: same offset now and in six months.
City cityForDevice(DateTime now) {
  final later = DateTime(now.year, now.month + 6, now.day);
  bool matches(City city, DateTime at) =>
      city.offsetAt(at.toUtc()) == at.timeZoneOffset.inMinutes;
  return cityCatalog.firstWhere(
    (city) => matches(city, now) && matches(city, later),
    orElse: () => cityCatalog.first,
  );
}
