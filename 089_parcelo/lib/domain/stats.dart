import 'carrier.dart';
import 'shipment.dart';

class DeliveryStats {
  DeliveryStats(Iterable<Shipment> shipments)
    : delivered = shipments.where((s) => s.isDelivered).toList();

  final List<Shipment> delivered;

  int get onTime => delivered.where((s) => !s.isLate(s.finishedAt!)).length;

  double get onTimeRate => delivered.isEmpty ? 0 : onTime / delivered.length;

  double get averageDays => delivered.isEmpty
      ? 0
      : delivered.fold<double>(
              0,
              (sum, s) => sum + s.transitTime!.inHours / 24,
            ) /
            delivered.length;
}

/// Record of each carrier with deliveries, most reliable first. Ties go to the
/// faster one.
List<(Carrier, DeliveryStats)> carrierRanking(Iterable<Shipment> shipments) =>
    [
      for (final carrier in Carrier.values)
        if (DeliveryStats(shipments.where((s) => s.carrier == carrier))
            case final stats when stats.delivered.isNotEmpty)
          (carrier, stats),
    ]..sort((a, b) {
      final byRate = b.$2.onTimeRate.compareTo(a.$2.onTimeRate);
      return byRate != 0
          ? byRate
          : a.$2.averageDays.compareTo(b.$2.averageDays);
    });

/// Deliveries per calendar month, oldest first.
List<(DateTime, int)> monthlyDeliveries(
  Iterable<Shipment> shipments,
  DateTime now, {
  int months = 6,
}) => [
  for (var back = months - 1; back >= 0; back--)
    (
      DateTime(now.year, now.month - back),
      shipments
          .where(
            (s) =>
                s.isDelivered &&
                DateTime(s.finishedAt!.year, s.finishedAt!.month) ==
                    DateTime(now.year, now.month - back),
          )
          .length,
    ),
];
