import 'package:fleetview/core/core.dart';

import 'fuel.dart';
import 'trip.dart';
import 'vehicle.dart';
import 'workshop.dart';

/// Spending and use of the fleet over the last [months] calendar months.
class CostReport {
  CostReport({
    required List<FuelLog> fuel,
    required List<WorkOrder> orders,
    required List<Trip> trips,
    required this.now,
    this.months = 6,
  }) : from = DateTime(now.year, now.month - months + 1) {
    this.fuel = fuel.where((l) => _inside(l.date)).toList();
    this.orders = orders
        .where((o) => o.doneAt != null && _inside(o.doneAt!))
        .toList();
    delivered = trips
        .where((t) => t.deliveredAt != null && _inside(t.deliveredAt!))
        .toList();
  }

  final DateTime now;
  final int months;
  final DateTime from;
  late final List<FuelLog> fuel;
  late final List<WorkOrder> orders;
  late final List<Trip> delivered;

  bool _inside(DateTime d) => !d.isBefore(from) && !d.isAfter(now);

  int get fuelCents => fuel.fold(0, (sum, l) => sum + l.cents);
  int get repairCents => orders.fold(0, (sum, o) => sum + o.total);
  int get total => fuelCents + repairCents;

  /// `(month, fuel, repairs)` in cents, oldest first.
  List<(DateTime, int, int)> get monthly => [
    for (var i = 0; i < months; i++)
      () {
        final month = DateTime(from.year, from.month + i);
        bool same(DateTime d) => d.year == month.year && d.month == month.month;
        return (
          month,
          fuel.where((l) => same(l.date)).fold(0, (s, l) => s + l.cents),
          orders.where((o) => same(o.doneAt!)).fold(0, (s, o) => s + o.total),
        );
      }(),
  ];

  int costOf(String vehicleId) =>
      fuel
          .where((l) => l.vehicleId == vehicleId)
          .fold(0, (sum, l) => sum + l.cents) +
      orders
          .where((o) => o.vehicleId == vehicleId)
          .fold(0, (sum, o) => sum + o.total);

  /// Distance between the first and last fuel reading of a vehicle.
  int kmOf(String vehicleId) {
    final readings = [
      for (final l in fuel)
        if (l.vehicleId == vehicleId) l.odometer,
    ]..sort();
    return readings.length < 2 ? 0 : readings.last - readings.first;
  }

  double? centsPerKm(String vehicleId) {
    final km = kmOf(vehicleId);
    return km == 0 ? null : costOf(vehicleId) / km;
  }

  /// Share of delivered trips that arrived within 15 minutes of the plan.
  double? get onTime {
    if (delivered.isEmpty) return null;
    final good = delivered.where(
      (t) => !t.deliveredAt!.isAfter(
        t.departAt.add(t.driving + const Duration(minutes: 15)),
      ),
    );
    return good.length / delivered.length;
  }

  /// Vehicle costs as CSV, dearest first.
  String toCsv(List<Vehicle> vehicles) => [
    'Vehicle,Plate,Cost,Kilometres,Cost per km',
    for (final v in [
      ...vehicles,
    ]..sort((a, b) => costOf(b.id).compareTo(costOf(a.id))))
      [
        '"${v.name.replaceAll('"', '""')}"',
        '"${v.plate.replaceAll('"', '""')}"',
        (costOf(v.id) / 100).toStringAsFixed(2),
        kmOf(v.id),
        centsPerKm(v.id) == null
            ? ''
            : (centsPerKm(v.id)! / 100).toStringAsFixed(3),
      ].join(','),
  ].join('\r\n');
}

String money(num cents) =>
    Fmt.money(cents / 100, decimals: cents % 100 == 0 ? 0 : 2);
