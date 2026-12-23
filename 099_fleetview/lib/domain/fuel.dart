import 'package:fleetview/core/core.dart';

class FuelLog extends Entity {
  const FuelLog({
    required this.id,
    required this.vehicleId,
    required this.date,
    required this.litres,
    required this.cents,
    required this.odometer,
    this.isFull = true,
  });

  @override
  final String id;
  final String vehicleId;
  final DateTime date;
  final double litres;
  final int cents;
  final int odometer;
  final bool isFull;

  double get centsPerLitre => cents / litres;

  @override
  List<Object?> get props => [
    id,
    vehicleId,
    date,
    litres,
    cents,
    odometer,
    isFull,
  ];
}

class Consumption {
  const Consumption(this.log, this.per100km);

  /// The full tank that closes the measured distance.
  final FuelLog log;
  final double per100km;
}

/// Litres per 100 km between full tanks of one vehicle, oldest first. Partial
/// fills in between count towards the next full one.
List<Consumption> consumption(List<FuelLog> logs) {
  final sorted = [...logs]..sort((a, b) => a.odometer.compareTo(b.odometer));
  final result = <Consumption>[];
  int? since;
  var litres = 0.0;
  for (final log in sorted) {
    if (since != null) litres += log.litres;
    if (!log.isFull) continue;
    if (since != null && log.odometer > since) {
      result.add(Consumption(log, litres / (log.odometer - since) * 100));
    }
    since = log.odometer;
    litres = 0;
  }
  return result;
}

double? averageConsumption(List<Consumption> values) => values.isEmpty
    ? null
    : values.fold<double>(0, (sum, c) => sum + c.per100km) / values.length;

/// Fills that used at least 25% more than the average of the others, which can
/// mean a leak, theft or a typing mistake. Needs three measurements.
List<Consumption> unusualFills(List<Consumption> values) => values.length < 3
    ? const []
    : values.where((c) {
        final others = averageConsumption([
          for (final v in values)
            if (v != c) v,
        ])!;
        return c.per100km > others * 1.25;
      }).toList();

/// Why [odometer] is impossible for a fill on [date], or null. The reading must
/// fit between the fills before and after it.
String? odometerProblem(int odometer, DateTime date, List<FuelLog> logs) {
  final before = logs
      .where((l) => l.date.isBefore(date))
      .fold(0, (max, l) => l.odometer > max ? l.odometer : max);
  final after = logs.where((l) => l.date.isAfter(date)).map((l) => l.odometer);
  if (odometer < before) {
    return 'Lower than the ${Fmt.number(before)} km before';
  }
  if (after.any((km) => km < odometer)) return 'Higher than a later fill';
  return null;
}
