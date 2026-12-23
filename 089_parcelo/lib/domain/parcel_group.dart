import 'package:parcelo/core/core.dart';

import 'shipment.dart';

/// Sections of the parcel list, in the order they matter.
enum ParcelGroup {
  action('Needs you'),
  late('Running late'),
  today('Today'),
  tomorrow('Tomorrow'),
  later('Coming up'),
  arrived('Arrived');

  const ParcelGroup(this.label);

  final String label;

  static ParcelGroup of(Shipment s, DateTime now) {
    if (s.isFinished) return arrived;
    if (s.status.needsAction && !s.isOutgoing) return action;
    final days = s.eta.dateOnly.difference(now.dateOnly).inDays;
    if (days < 0) return late;
    if (days == 0) return today;
    return days == 1 ? tomorrow : later;
  }
}

/// Non-empty groups in display order, each sorted by due date; arrivals show
/// the newest first.
Map<ParcelGroup, List<Shipment>> groupParcels(
  Iterable<Shipment> shipments,
  DateTime now,
) {
  final groups = {for (final g in ParcelGroup.values) g: <Shipment>[]};
  for (final s in shipments) {
    groups[ParcelGroup.of(s, now)]!.add(s);
  }
  for (final MapEntry(key: group, value: list) in groups.entries) {
    list.sort(
      group == ParcelGroup.arrived
          ? (a, b) => b.finishedAt!.compareTo(a.finishedAt!)
          : (a, b) => a.eta.compareTo(b.eta),
    );
  }
  return groups..removeWhere((_, list) => list.isEmpty);
}
