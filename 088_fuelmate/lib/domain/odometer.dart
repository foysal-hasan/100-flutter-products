import 'dart:math' as math;

import 'fuel.dart';
import 'service.dart';
import 'trip.dart';
import 'vehicle.dart';

/// A dated odometer reading.
typedef Reading = ({String id, DateTime date, int odometer});

/// Readings of one vehicle from every kind of entry, oldest first.
List<Reading> readingsOf({
  required String vehicleId,
  required Iterable<FillUp> fills,
  required Iterable<ServiceRecord> records,
  required Iterable<Trip> trips,
}) => [
  for (final f in fills)
    if (f.vehicleId == vehicleId)
      (id: f.id, date: f.date, odometer: f.odometer),
  for (final r in records)
    if (r.vehicleId == vehicleId)
      (id: r.id, date: r.date, odometer: r.odometer),
  for (final t in trips)
    if (t.vehicleId == vehicleId)
      (id: t.id, date: t.date, odometer: t.endOdometer),
]..sort((a, b) => a.date.compareTo(b.date));

int currentOdometer(Vehicle vehicle, Iterable<Reading> readings) =>
    readings.fold(vehicle.startOdometer, (m, r) => math.max(m, r.odometer));

/// The reading that contradicts [odometer] on [date]: an earlier day with a
/// higher value or a later day with a lower one. Null when plausible.
Reading? conflictingReading({
  required Iterable<Reading> readings,
  required DateTime date,
  required int odometer,
  String? ignoreId,
}) {
  final day = DateTime(date.year, date.month, date.day);
  for (final reading in readings) {
    if (reading.id == ignoreId) continue;
    final other = DateTime(
      reading.date.year,
      reading.date.month,
      reading.date.day,
    );
    if (other.isBefore(day) && reading.odometer > odometer ||
        other.isAfter(day) && reading.odometer < odometer) {
      return reading;
    }
  }
  return null;
}

/// Average daily distance over the last [days], or zero with too little data.
double kmPerDay(List<Reading> readings, DateTime now, {int days = 90}) {
  final recent = readings
      .where((r) => now.difference(r.date).inDays <= days)
      .toList();
  if (recent.length < 2) return 0;
  final span = recent.last.date.difference(recent.first.date).inDays;
  if (span < 7) return 0;
  return (recent.last.odometer - recent.first.odometer) / span;
}
