import 'package:fuelmate/core/core.dart';

import 'vehicle.dart';

/// Display units. Everything is stored in kilometres and litres.
enum UnitSystem {
  metric('Kilometres, L/100 km'),
  metricPerLitre('Kilometres, km/L'),
  us('Miles, US gallons, mpg'),
  uk('Miles, litres, mpg');

  const UnitSystem(this.label);

  final String label;

  static const _kmPerMile = 1.609344;
  static const _litresPerGallon = 3.785411784;
  static const _litresPerImperialGallon = 4.54609;

  bool get _isMiles => this == us || this == uk;

  String get distanceUnit => _isMiles ? 'mi' : 'km';

  double distanceFromKm(num km) => _isMiles ? km / _kmPerMile : km.toDouble();
  double distanceToKm(num shown) =>
      _isMiles ? shown * _kmPerMile : shown.toDouble();

  String distance(num km) => '${Fmt.number(distanceFromKm(km))} $distanceUnit';

  String volumeUnit(FuelType fuel) => fuel.isElectric
      ? 'kWh'
      : this == us
      ? 'gal'
      : 'L';

  double _volumeFactor(FuelType fuel) =>
      this == us && !fuel.isElectric ? _litresPerGallon : 1;

  double volumeFromLitres(double litres, FuelType fuel) =>
      litres / _volumeFactor(fuel);
  double volumeToLitres(double shown, FuelType fuel) =>
      shown * _volumeFactor(fuel);

  String volume(double litres, FuelType fuel) =>
      '${Fmt.number(volumeFromLitres(litres, fuel), decimals: 1)} '
      '${volumeUnit(fuel)}';

  /// Price per litre shown per display unit, and back.
  double unitPriceFromLitres(double price, FuelType fuel) =>
      price * _volumeFactor(fuel);
  double unitPriceToLitres(double shown, FuelType fuel) =>
      shown / _volumeFactor(fuel);

  String consumptionUnit(FuelType fuel) => switch (this) {
    metric => fuel.isElectric ? 'kWh/100 km' : 'L/100 km',
    metricPerLitre => fuel.isElectric ? 'km/kWh' : 'km/L',
    us || uk => fuel.isElectric ? 'mi/kWh' : 'mpg',
  };

  /// Whether a larger number means better economy.
  bool get isHigherBetter => this != metric;

  double consumptionFromPer100(double per100, FuelType fuel) => switch (this) {
    metric => per100,
    metricPerLitre => 100 / per100,
    _ when fuel.isElectric => 100 / per100 / _kmPerMile,
    us => 100 / per100 / _kmPerMile * _litresPerGallon,
    uk => 100 / per100 / _kmPerMile * _litresPerImperialGallon,
  };

  String consumption(double per100, FuelType fuel) =>
      '${consumptionFromPer100(per100, fuel).toStringAsFixed(1)} '
      '${consumptionUnit(fuel)}';
}
