import 'package:fuelmate/core/core.dart';

/// One stop at a pump or charger. [amount] is litres, or kWh for electric cars.
class FillUp extends Entity {
  const FillUp({
    required this.id,
    required this.vehicleId,
    required this.date,
    required this.odometer,
    required this.amount,
    required this.totalCents,
    required this.station,
    this.isFull = true,
    this.missedPrevious = false,
    this.notes = '',
  });

  @override
  final String id;
  final String vehicleId;
  final DateTime date;
  final int odometer;
  final double amount;
  final int totalCents;
  final String station;

  /// Partial fills count towards the next full one.
  final bool isFull;

  /// An earlier stop was not logged, so distance before this one is unusable.
  final bool missedPrevious;
  final String notes;

  /// Currency units per litre or kWh.
  double get unitPrice => totalCents / 100 / amount;

  @override
  List<Object?> get props => [
    id,
    vehicleId,
    date,
    odometer,
    amount,
    totalCents,
    station,
    isFull,
    missedPrevious,
    notes,
  ];
}

/// Distance driven between two full tanks and the fuel it took.
class FuelSegment {
  const FuelSegment({
    required this.from,
    required this.to,
    required this.amount,
    required this.cents,
  });

  final FillUp from;
  final FillUp to;
  final double amount;
  final int cents;

  int get km => to.odometer - from.odometer;

  /// Litres or kWh per 100 km.
  double get per100 => amount / km * 100;
}

List<FillUp> fillUpsOf(Iterable<FillUp> all, String vehicleId) =>
    all.where((f) => f.vehicleId == vehicleId).toList()
      ..sort((a, b) => a.odometer.compareTo(b.odometer));

/// Full-to-full segments of odometer-sorted fills. Partial fills add to the
/// segment they fall in, and a missed fill breaks the chain.
List<FuelSegment> fuelSegments(List<FillUp> sorted) {
  final segments = <FuelSegment>[];
  FillUp? anchor;
  var amount = 0.0;
  var cents = 0;
  for (final fill in sorted) {
    if (anchor == null || fill.missedPrevious) {
      anchor = fill.isFull ? fill : null;
      amount = 0;
      cents = 0;
      continue;
    }
    amount += fill.amount;
    cents += fill.totalCents;
    if (!fill.isFull || fill.odometer <= anchor.odometer) continue;
    segments.add(
      FuelSegment(from: anchor, to: fill, amount: amount, cents: cents),
    );
    anchor = fill;
    amount = 0;
    cents = 0;
  }
  return segments;
}

/// Distance-weighted consumption per 100 km, or null without a segment.
double? averagePer100(List<FuelSegment> segments) {
  final km = segments.fold(0, (sum, s) => sum + s.km);
  if (km == 0) return null;
  return segments.fold<double>(0, (sum, s) => sum + s.amount) / km * 100;
}

/// Distance left on what is in the tank, or null when it cannot be estimated.
int? remainingRange({
  required List<FillUp> fills,
  required double capacity,
  required int odometer,
}) {
  final average = averagePer100(fuelSegments(fills));
  final last = fills.lastIndexWhere((f) => f.isFull);
  if (average == null || last < 0) return null;
  final topUps = fills
      .skip(last + 1)
      .fold<double>(0, (sum, f) => sum + f.amount);
  final used = (odometer - fills[last].odometer) * average / 100;
  final left = (capacity + topUps - used).clamp(0.0, capacity);
  return (left / average * 100).round();
}

typedef FillAmounts = ({double amount, double unitPrice, int totalCents});

/// Works out the missing one of amount, unit price and total. When all three
/// are given, the total wins because that is what was paid.
FillAmounts? solveFill({double? amount, double? unitPrice, double? total}) {
  bool ok(double? value) => value != null && value.isFinite && value > 0;
  if (ok(total) && ok(amount)) {
    return (
      amount: amount!,
      unitPrice: total! / amount,
      totalCents: (total * 100).round(),
    );
  }
  if (ok(total) && ok(unitPrice)) {
    return (
      amount: total! / unitPrice!,
      unitPrice: unitPrice,
      totalCents: (total * 100).round(),
    );
  }
  if (ok(amount) && ok(unitPrice)) {
    return (
      amount: amount!,
      unitPrice: unitPrice!,
      totalCents: (amount * unitPrice * 100).round(),
    );
  }
  return null;
}

/// Prices paid at one station.
class StationStats {
  const StationStats({required this.name, required this.fills});

  final String name;

  /// Oldest first.
  final List<FillUp> fills;

  double get latestPrice => fills.last.unitPrice;

  /// Weighted by amount, so big fills count more.
  double get averagePrice =>
      totalCents / 100 / fills.fold<double>(0, (sum, f) => sum + f.amount);

  int get totalCents => fills.fold(0, (sum, f) => sum + f.totalCents);
}

/// Stations visited, cheapest average first.
List<StationStats> stationStats(Iterable<FillUp> fills) {
  final groups = <String, List<FillUp>>{};
  for (final fill in fills) {
    groups.putIfAbsent(fill.station, () => []).add(fill);
  }
  return [
    for (final MapEntry(key: name, value: visits) in groups.entries)
      StationStats(
        name: name,
        fills: visits..sort((a, b) => a.date.compareTo(b.date)),
      ),
  ]..sort((a, b) => a.averagePrice.compareTo(b.averagePrice));
}
