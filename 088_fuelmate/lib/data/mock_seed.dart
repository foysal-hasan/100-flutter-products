import 'dart:math' as math;

import 'package:fuelmate/core/core.dart';

import '../domain/costs.dart';
import '../domain/fuel.dart';
import '../domain/service.dart';
import '../domain/trip.dart';
import '../domain/vehicle.dart';
import 'mappers.dart';
import 'seed_tables.dart';

const _vehicles = [
  Vehicle(
    id: 'v1',
    name: 'Orion Hatch',
    plate: 'FTA 2207',
    model: 'Orion 1.4 Touring',
    year: 2021,
    startOdometer: 41200,
    capacity: 45,
  ),
  Vehicle(
    id: 'v2',
    name: 'Trailer Max',
    plate: 'GHB 7710',
    model: 'Maxon Carrier 2.0',
    year: 2018,
    startOdometer: 88300,
    capacity: 70,
    fuel: FuelType.diesel,
    body: BodyStyle.van,
    colorValue: 0xFF475569,
  ),
  Vehicle(
    id: 'v3',
    name: 'City Spark',
    plate: 'EVK 3051',
    model: 'Spark e-Go',
    year: 2024,
    startOdometer: 6100,
    capacity: 42,
    fuel: FuelType.electric,
    colorValue: 0xFF0E9F8E,
  ),
];

/// Km driven per day by each vehicle.
const _pace = {'v1': 42.0, 'v2': 31.0, 'v3': 24.0};
const _days = 224;

/// Odometer [daysAgo] days ago: steady driving with a gentle weekly swing, and
/// always increasing.
int _odometer(String vehicleId, double daysAgo) {
  final day = _days - daysAgo;
  final start = _vehicles.firstWhere((v) => v.id == vehicleId).startOdometer;
  return (start + _pace[vehicleId]! * day + 24 * (1 + math.sin(day / 9)))
      .round();
}

DateTime _ago(int days, [int hour = 17, int minute = 40]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - days, hour, minute);
}

const _pumps = [
  ('Redline Fuel, Ring Road', 1.689),
  ('Corner Pump', 1.749),
  ('Hillway Energy', 1.719),
  ('Redline Fuel, Ring Road', 1.699),
  ('Bluebird Station', 1.779),
];
const _chargers = [
  ('Home charger', 0.21),
  ('Voltline Mall', 0.49),
  ('Home charger', 0.21),
];

/// Fills every [every] days with [rates] per 100 km. Every sixth fill is partial.
List<FillUp> _fills(
  String vehicleId,
  int every,
  int lastDaysAgo,
  List<double> rates,
) {
  final stops = vehicleId == 'v3' ? _chargers : _pumps;
  final fills = <FillUp>[];
  var carried = 0.0;
  for (final (i, rate) in rates.indexed) {
    final daysAgo = lastDaysAgo + (rates.length - 1 - i) * every;
    final odometer = _odometer(vehicleId, daysAgo.toDouble());
    final needed = i == 0
        ? rate * 5.6
        : (odometer - fills.last.odometer) * rate / 100 + carried;
    final isFull = i % 6 != 4;
    final amount = double.parse(
      (isFull ? needed : needed * 0.55).toStringAsFixed(2),
    );
    carried = isFull ? 0 : needed - amount;
    final (station, base) = stops[i % stops.length];
    // Prices drift up slowly over the months.
    final price = base + (vehicleId == 'v3' ? 0 : i * 0.006);
    fills.add(
      FillUp(
        id: '$vehicleId-f${i + 1}',
        vehicleId: vehicleId,
        date: _ago(daysAgo),
        odometer: odometer,
        amount: amount,
        totalCents: (amount * price * 100).round(),
        station: station,
        isFull: isFull,
        notes: i == rates.length - 3 ? 'Motorway run with a full boot' : '',
      ),
    );
  }
  return fills;
}

MockSeed _build() => {
  'vehicles': _vehicles.map(vehicleToJson).toList(),
  'fillups': [
    ..._fills('v1', 13, 4, const [
      6.9, 7.1, 6.6, 6.4, 6.5, 6.2, 6.0, 6.3, 6.1, 6.4, 6.6, 6.8, //
      6.5, 7.2, 7.0, 6.7,
    ]),
    ..._fills('v2', 21, 7, const [
      9.8, 10.1, 9.6, 9.9, 10.4, 9.7, 9.5, 10.2, 10.0, 9.8, //
    ]),
    ..._fills('v3', 9, 1, const [
      15.8, 14.9, 14.2, 14.6, 15.1, 15.9, 16.8, 17.2, 16.4, 17.0, //
    ]),
  ].map(fillUpToJson).toList(),
  'expenses': [
    for (final (i, (vehicleId, category, cents, days, note))
        in seedExpenses.indexed)
      expenseToJson(
        Expense(
          id: 'e${i + 1}',
          vehicleId: vehicleId,
          category: category,
          cents: cents,
          date: _ago(days, 12),
          note: note,
        ),
      ),
  ],
  'service_tasks': [
    for (final (id, vehicleId, title, km, months, days) in seedTasks)
      taskToJson(
        ServiceTask(
          id: id,
          vehicleId: vehicleId,
          title: title,
          intervalKm: km,
          intervalMonths: months,
          lastOdometer: _odometer(vehicleId, days.toDouble()),
          lastDate: _ago(days, 10),
        ),
      ),
  ],
  'service_records': [
    for (final (i, (vehicleId, taskId, title, cents, days, workshop, notes))
        in seedRecords.indexed)
      recordToJson(
        ServiceRecord(
          id: 'r${i + 1}',
          vehicleId: vehicleId,
          taskId: taskId,
          title: title,
          date: _ago(days, 10),
          odometer: _odometer(vehicleId, days.toDouble()),
          cents: cents,
          workshop: workshop,
          notes: notes,
        ),
      ),
  ],
  'trips': [
    for (final (i, (vehicleId, days, km, from, to, purpose, notes))
        in seedTrips.indexed)
      tripToJson(
        Trip(
          id: 't${i + 1}',
          vehicleId: vehicleId,
          date: _ago(days, 9, 15),
          from: from,
          to: to,
          startOdometer: _odometer(vehicleId, days.toDouble()) - km,
          endOdometer: _odometer(vehicleId, days.toDouble()),
          purpose: purpose,
          notes: notes,
        ),
      ),
  ],
  'documents': [
    for (final (i, (vehicleId, kind, number, issuer, days))
        in seedDocuments.indexed)
      documentToJson(
        VehicleDocument(
          id: 'd${i + 1}',
          vehicleId: vehicleId,
          kind: kind,
          number: number,
          issuer: issuer,
          expiresOn: _ago(-days, 0, 0),
        ),
      ),
  ],
};

final MockSeed mockSeed = _build();
