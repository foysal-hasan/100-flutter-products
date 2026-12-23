import 'package:fleetview/app.dart';
import 'package:fleetview/data/mappers.dart';
import 'package:fleetview/data/mock_seed.dart';
import 'package:fleetview/domain/audit.dart';
import 'package:fleetview/domain/costs.dart';
import 'package:fleetview/domain/driver.dart';
import 'package:fleetview/domain/fuel.dart';
import 'package:fleetview/domain/geo.dart';
import 'package:fleetview/domain/trip.dart';
import 'package:fleetview/domain/vehicle.dart';
import 'package:fleetview/domain/workshop.dart';

import 'support/test_app.dart';

final _now = DateTime(2026, 5, 4, 8);

Vehicle _vehicle({
  int odometer = 10000,
  int servicedKm = 0,
  DateTime? servicedAt,
  bool inWorkshop = false,
  DateTime? insurance,
}) => Vehicle(
  id: 'v',
  name: 'Van',
  plate: 'A-1',
  kind: VehicleKind.van,
  odometer: odometer,
  servicedKm: servicedKm,
  servicedAt: servicedAt ?? DateTime(2026, 4),
  inWorkshop: inWorkshop,
  payloadKg: 1000,
  papers: {Paper.insurance: insurance ?? DateTime(2027)},
);

Driver _driver({Set<String> licences = const {'B'}, bool onLeave = false}) =>
    Driver(
      id: 'd',
      name: 'Dee',
      phone: '',
      licences: licences,
      licenceUntil: DateTime(2027),
      onLeave: onLeave,
    );

Trip _trip({
  String id = '1',
  DateTime? depart,
  int kg = 500,
  String to = 'port',
  String vehicleId = 'v',
}) => Trip(
  id: id,
  vehicleId: vehicleId,
  driverId: 'd',
  fromId: 'depot',
  toId: to,
  departAt: depart ?? DateTime(2026, 5, 4, 10),
  cargo: 'Boxes',
  weightKg: kg,
);

List<String> _problems(
  Trip trip, {
  Vehicle? vehicle,
  Driver? driver,
  List<Trip> others = const [],
  int hours = 9,
}) => tripProblems(
  trip,
  vehicle: vehicle ?? _vehicle(),
  driver: driver ?? _driver(),
  trips: others,
  maxDrivingHours: hours,
);

FuelLog _fill(int km, double litres, {bool full = true, DateTime? date}) =>
    FuelLog(
      id: '$km',
      vehicleId: 'v',
      date: date ?? DateTime(2026, 5).add(Duration(hours: km ~/ 100)),
      litres: litres,
      cents: (litres * 150).round(),
      odometer: km,
      isFull: full,
    );

void main() {
  smokeTest(
    name: 'fleetview',
    seed: mockSeed,
    app: (s) => FleetViewApp(services: s),
  );

  test('vehicles follow the roads', () {
    final path = route(place('depot'), place('port'));
    expect(path, hasLength(3));
    expect(pointAlong(path, 0), path.first);
    expect(pointAlong(path, 1), path.last);
    final half = pointAlong(path, 0.5);
    expect(half.y, path.first.y, reason: 'still on the first road');
    expect(routeKm(path), closeTo(91, 1));
    expect(route(place('depot'), place('depot')).length, 2);
  });

  group('dispatch rules', () {
    test('a sound trip has no problems', () {
      expect(_problems(_trip()), isEmpty);
    });

    test('load, licence, papers, workshop and leave are checked', () {
      expect(_problems(_trip(kg: 1200)).single, contains('200 kg over'));
      expect(
        _problems(_trip(), driver: _driver(licences: {'C'})).single,
        contains('class B'),
      );
      expect(
        _problems(_trip(), vehicle: _vehicle(insurance: DateTime(2026, 5, 3))),
        ['Van: insurance expired.'],
      );
      expect(
        _problems(_trip(), vehicle: _vehicle(insurance: DateTime(2026, 5, 4))),
        isEmpty,
        reason: 'papers are valid on their last day',
      );
      expect(_problems(_trip(), vehicle: _vehicle(inWorkshop: true)), [
        'Van is in the workshop.',
      ]);
      expect(_problems(_trip(), driver: _driver(onLeave: true)), hasLength(1));
      expect(_problems(_trip(to: 'depot')), isNotEmpty);
    });

    test('overlaps block vehicle and driver, back to back is fine', () {
      final first = _trip();
      expect(
        _problems(
          _trip(id: '2', depart: first.departAt.add(first.driving ~/ 2)),
          others: [first],
        ),
        hasLength(2),
      );
      expect(
        _problems(
          _trip(id: '2', depart: first.arriveAt),
          others: [first],
        ),
        isEmpty,
      );
    });

    test('driving hours add up per day', () {
      final first = _trip();
      final second = _trip(id: '2', depart: DateTime(2026, 5, 4, 14));
      expect(_problems(second, others: [first], hours: 3), hasLength(1));
      expect(
        _problems(
          _trip(id: '2', depart: DateTime(2026, 5, 5, 6)),
          others: [first],
          hours: 3,
        ),
        isEmpty,
      );
    });
  });

  test('progress and lateness follow the clock', () {
    final start = DateTime(2026, 5, 4, 6);
    final trip = _trip().copyWith(status: TripStatus.driving, startedAt: start);
    expect(trip.progress(start.add(trip.driving ~/ 2)), closeTo(0.5, 0.01));
    expect(trip.isLate(trip.arriveAt), isFalse);
    expect(trip.isLate(trip.arriveAt.add(const Duration(minutes: 16))), isTrue);
    expect(_trip().isLate(DateTime(2026, 5, 4, 10, 16)), isTrue);
  });

  group('service', () {
    test('is due by distance or time', () {
      expect(_vehicle().serviceLevel(_now), DueLevel.fine);
      expect(_vehicle(odometer: 14000).serviceLevel(_now), DueLevel.soon);
      expect(_vehicle(odometer: 15001).serviceLevel(_now), DueLevel.overdue);
      expect(
        _vehicle(servicedAt: DateTime(2025, 5, 10)).serviceLevel(_now),
        DueLevel.soon,
      );
      expect(
        _vehicle(servicedAt: DateTime(2025, 5, 3)).serviceLevel(_now),
        DueLevel.overdue,
      );
    });

    test('finishing restarts the interval and frees the vehicle', () {
      final order = WorkOrder(
        id: '1',
        vehicleId: 'v',
        title: 'Service',
        createdAt: _now,
        isService: true,
        grounds: true,
      );
      final vehicle = _vehicle(odometer: 16000, inWorkshop: true);
      final (done, freed) = finishOrder(order, vehicle, [order], _now);
      expect(done.isOpen, isFalse);
      expect(freed.inWorkshop, isFalse);
      expect(freed.kmToService, 15000);
      final other = WorkOrder(
        id: '2',
        vehicleId: 'v',
        title: 'Brakes',
        createdAt: _now,
        grounds: true,
      );
      expect(
        finishOrder(order, vehicle, [order, other], _now).$2.inWorkshop,
        isTrue,
      );
    });

    test('changed costs need a new approval', () {
      final order = WorkOrder(
        id: '1',
        vehicleId: 'v',
        title: '',
        createdAt: _now,
        lines: const [CostLine('Part', 60000)],
      );
      expect(order.needsApproval(50000), isTrue);
      final approved = order.copyWith(approvedBy: 'M');
      expect(approved.needsApproval(50000), isFalse);
      expect(
        approved
            .withLines(const [CostLine('Part', 70000)])
            .needsApproval(50000),
        isTrue,
      );
    });

    test('a failed critical item grounds the vehicle', () {
      Inspection check(Set<CheckItem> failed) => Inspection(
        id: 'i',
        vehicleId: 'v',
        at: _now,
        by: 'M',
        failed: failed,
      );
      expect(check(const {}).toOrder('9'), isNull);
      expect(check(const {CheckItem.mirrors}).toOrder('9')!.grounds, isFalse);
      expect(check(const {CheckItem.brakes}).toOrder('9')!.grounds, isTrue);
    });
  });

  group('fuel', () {
    test('consumption spans full tanks and includes partial fills', () {
      final values = consumption([
        _fill(1000, 40),
        _fill(1300, 10, full: false),
        _fill(1500, 40),
      ]);
      expect(values.single.per100km, 10);
      expect(consumption([_fill(1000, 40)]), isEmpty);
    });

    test('marks fills far above the others', () {
      final values = consumption([
        _fill(1000, 40),
        _fill(1500, 50),
        _fill(2000, 50),
        _fill(2500, 75),
      ]);
      expect(unusualFills(values).single.log.odometer, 2500);
    });

    test('odometer readings must fit in between', () {
      final logs = [
        _fill(1000, 40, date: DateTime(2026, 5)),
        _fill(2000, 40, date: DateTime(2026, 5, 10)),
      ];
      expect(odometerProblem(1500, DateTime(2026, 5, 5), logs), isNull);
      expect(odometerProblem(900, DateTime(2026, 5, 5), logs), isNotNull);
      expect(odometerProblem(2100, DateTime(2026, 5, 5), logs), isNotNull);
      expect(odometerProblem(2100, DateTime(2026, 5, 11), logs), isNull);
    });
  });

  test('reports group by month across a year boundary', () {
    final report = CostReport(
      fuel: [
        _fill(1000, 10, date: DateTime(2025, 12, 9)),
        _fill(2000, 20, date: DateTime(2026, 1, 3)),
        _fill(500, 99, date: DateTime(2025, 11, 30)),
      ],
      orders: const [],
      trips: const [],
      now: DateTime(2026, 1, 15),
      months: 2,
    );
    expect(report.monthly.map((m) => m.$2), [1500, 3000]);
    expect(report.centsPerKm('v'), 4.5);
    expect(report.onTime, isNull);
  });

  test('safety score forgets old events and halves coached ones', () {
    SafetyEvent event(int days, {bool coached = false}) => SafetyEvent(
      id: '$days',
      driverId: 'd',
      vehicleId: 'v',
      kind: SafetyKind.phone,
      at: _now.subtract(Duration(days: days)),
      coached: coached,
    );
    expect(safetyScore('d', [event(1)], _now), 90);
    expect(safetyScore('d', [event(1, coached: true)], _now), 95);
    expect(safetyScore('d', [event(30)], _now), 100);
  });

  test('alerts put urgent problems first', () {
    final alerts = fleetAlerts(
      vehicles: [_vehicle(odometer: 14500, insurance: DateTime(2026, 5))],
      drivers: const [],
      trips: const [],
      orders: const [],
      safety: const [],
      approvalCents: 1,
      now: _now,
    );
    expect(alerts.map((a) => a.kind), [AlertKind.paper, AlertKind.service]);
    expect(alerts.first.urgent, isTrue);
  });

  test('records survive a JSON round trip', () {
    final vehicle = _vehicle();
    expect(vehicleFromJson(vehicleToJson(vehicle)), vehicle);
    final trip = _trip().copyWith(startedAt: _now);
    expect(tripFromJson(tripToJson(trip)), trip);
  });

  Future<void> start(WidgetTester tester) => pumpTestApp(
    tester,
    name: 'fleetview',
    seed: mockSeed,
    app: (s) => FleetViewApp(services: s),
  );

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('confirms a delivery and parks the vehicle', (tester) async {
    await start(tester);
    await tester.tap(find.text('Trips'));
    await settle(tester);
    await tester.open(find.textContaining('#2041'));
    await tester.open(find.text('Confirm delivery'));
    await tester.enterText(find.byType(TextFormField), 'R. Lind');
    await tester.open(find.text('Confirm delivery').last);
    expect(find.text('Delivered'), findsWidgets);
    await tester.pageBack();
    await settle(tester);
    expect(find.textContaining('#2041'), findsNothing);
    await finish(tester);
  });

  testWidgets('approving an order unlocks the work', (tester) async {
    await start(tester);
    await tester.tap(find.text('Workshop'));
    await settle(tester);
    await tester.open(find.textContaining('#514'));
    expect(find.text('Waiting for approval'), findsOneWidget);
    await tester.open(find.textContaining(r'Approve $1,640'));
    expect(find.text('Start work'), findsOneWidget);
    await finish(tester);
  });
}
