import '../domain/trip.dart';
import 'seed_time.dart';

Trip _trip(
  int number,
  String vehicle,
  String driver,
  String from,
  String to,
  String cargo,
  int kg, {
  DateTime? depart,
  int? drivingFor,
  int lateBy = 0,
}) {
  final start = drivingFor == null ? depart! : ago(minutes: drivingFor);
  final trip = Trip(
    id: '$number',
    vehicleId: vehicle,
    driverId: driver,
    fromId: from,
    toId: to,
    cargo: cargo,
    weightKg: kg,
    departAt: start,
  );
  if (drivingFor != null) {
    return trip.copyWith(status: TripStatus.driving, startedAt: start);
  }
  if (start.isAfter(DateTime.now()) || number >= 2040) return trip;
  return trip.copyWith(
    status: TripStatus.delivered,
    startedAt: start,
    deliveredAt: start.add(trip.driving + Duration(minutes: lateBy)),
    receivedBy: const ['M. Okoye', 'R. Lind', 'S. Haas'][number % 3],
  );
}

List<Trip> seedTrips() {
  DateTime day(int offset, int hour) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + offset, hour);
  }

  const history = [
    ('v1', 'd0', 'depot', 'port', 'Steel coils', 8200, 6),
    ('v2', 'd1', 'port', 'mill', 'Machine parts', 5400, 0),
    ('v3', 'd2', 'depot', 'mart', 'Parcels', 640, 4),
    ('v5', 'd3', 'depot', 'clinic', 'Medical supplies', 310, 0),
    ('v6', 'd4', 'cold', 'mart', 'Frozen fish', 4800, 38),
    ('v7', 'd5', 'farm', 'cold', 'Fresh berries', 3900, 9),
    ('v8', 'd6', 'yard', 'mill', 'Timber', 9800, 0),
    ('v10', 'd7', 'air', 'depot', 'Air crew', 700, 0),
  ];
  return [
    _trip(
      2041,
      'v1',
      'd0',
      'depot',
      'port',
      'Pallets of tiles',
      7600,
      drivingFor: 48,
    ),
    _trip(
      2040,
      'v2',
      'd1',
      'port',
      'mill',
      'Engine blocks',
      6900,
      drivingFor: 74,
    ),
    _trip(
      2042,
      'v5',
      'd3',
      'clinic',
      'farm',
      'Lab samples',
      120,
      drivingFor: 35,
    ),
    _trip(2043, 'v6', 'd4', 'cold', 'mart', 'Ice cream', 5100, drivingFor: 66),
    _trip(
      2044,
      'v8',
      'd6',
      'yard',
      'air',
      'Aircraft stands',
      8800,
      drivingFor: 22,
    ),
    _trip(
      2045,
      'v10',
      'd7',
      'air',
      'mart',
      'Conference guests',
      900,
      drivingFor: 95,
    ),
    _trip(
      2046,
      'v3',
      'd2',
      'mart',
      'depot',
      'Returned parcels',
      410,
      depart: ago(minutes: 40),
    ),
    _trip(
      2047,
      'v7',
      'd5',
      'farm',
      'clinic',
      'Vegetable boxes',
      2800,
      depart: ahead(hours: 3),
    ),
    _trip(
      2048,
      'v9',
      'd8',
      'air',
      'depot',
      'Night shift staff',
      800,
      depart: day(1, 6),
    ),
    _trip(
      2049,
      'v1',
      'd0',
      'port',
      'yard',
      'Empty containers',
      4000,
      depart: day(1, 9),
    ),
    _trip(
      2050,
      'v6',
      'd4',
      'mart',
      'cold',
      'Dairy returns',
      2100,
      depart: day(2, 8),
    ),
    for (var i = 0; i < 24; i++)
      () {
        final h = history[i % history.length];
        return _trip(
          2039 - i,
          h.$1,
          h.$2,
          i < 8 ? h.$3 : h.$4,
          i < 8 ? h.$4 : h.$3,
          h.$5,
          h.$6,
          depart: day(-1 - i ~/ 2, 7 + i % 5),
          lateBy: h.$7,
        );
      }(),
  ];
}
