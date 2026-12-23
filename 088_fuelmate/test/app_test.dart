import 'package:fuelmate/app.dart';
import 'package:fuelmate/data/mock_seed.dart';
import 'package:fuelmate/domain/costs.dart';
import 'package:fuelmate/domain/fuel.dart';
import 'package:fuelmate/domain/notice.dart';
import 'package:fuelmate/domain/odometer.dart';
import 'package:fuelmate/domain/service.dart';
import 'package:fuelmate/domain/trip.dart';
import 'package:fuelmate/domain/units.dart';
import 'package:fuelmate/domain/vehicle.dart';

import 'support/test_app.dart';

FillUp _fill(
  int odometer,
  double amount, {
  bool isFull = true,
  bool missed = false,
  String station = 'A',
  int cents = 1000,
}) => FillUp(
  id: '$odometer',
  vehicleId: 'v',
  date: DateTime(2026, 1, odometer ~/ 100 + 1),
  odometer: odometer,
  amount: amount,
  totalCents: cents,
  station: station,
  isFull: isFull,
  missedPrevious: missed,
);

Trip _trip(int start, int end, {TripPurpose purpose = TripPurpose.business}) =>
    Trip(
      id: '$start',
      vehicleId: 'v',
      date: DateTime(2026, 1, 5),
      from: 'Home, upstairs',
      to: 'Office',
      startOdometer: start,
      endOdometer: end,
      purpose: purpose,
    );

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(390 * 2, 844 * 2)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'fuelmate',
    seed: mockSeed,
    app: (s) => FuelMateApp(services: s),
  );
}

void main() {
  smokeTest(
    name: 'fuelmate',
    seed: mockSeed,
    app: (s) => FuelMateApp(services: s),
  );

  group('consumption', () {
    test('partial fills count towards the next full tank', () {
      final segments = fuelSegments([
        _fill(100, 40),
        _fill(400, 10, isFull: false),
        _fill(600, 25),
      ]);
      expect(segments.single.km, 500);
      expect(segments.single.per100, closeTo(7, 1e-9));
      expect(segments.single.cents, 2000);
    });

    test('a missed entry breaks the chain', () {
      final segments = fuelSegments([
        _fill(100, 40),
        _fill(900, 30, missed: true),
        _fill(1400, 35),
      ]);
      expect(segments.single.from.odometer, 900);
      expect(averagePer100(segments), closeTo(7, 1e-9));
    });

    test('a missed partial fill waits for the next full tank', () {
      final segments = fuelSegments([
        _fill(100, 40),
        _fill(900, 10, missed: true, isFull: false),
        _fill(1000, 30),
        _fill(1500, 40),
      ]);
      expect(segments.single.from.odometer, 1000);
    });

    test('the average is weighted by distance', () {
      final segments = fuelSegments([
        _fill(0, 40),
        _fill(100, 10),
        _fill(1000, 45),
      ]);
      expect(averagePer100(segments), closeTo(5.5, 1e-9));
      expect(averagePer100(const []), isNull);
    });

    test('range shrinks with distance and never goes negative', () {
      final fills = [_fill(0, 40), _fill(1000, 50)];
      int? range(int odometer) =>
          remainingRange(fills: fills, capacity: 50, odometer: odometer);
      expect(range(1000), 1000);
      expect(range(1400), 600);
      expect(range(5000), 0);
    });
  });

  test('any two of amount, price and total give the third', () {
    expect(solveFill(amount: 40, unitPrice: 1.5)!.totalCents, 6000);
    expect(solveFill(unitPrice: 1.5, total: 60)!.amount, 40);
    expect(solveFill(amount: 40, total: 60)!.unitPrice, 1.5);
    expect(solveFill(amount: 40), isNull);
    expect(solveFill(amount: 0, total: 60), isNull);
  });

  test('stations are ranked by weighted average price', () {
    final stats = stationStats([
      _fill(100, 10, station: 'Dear', cents: 2000),
      _fill(200, 40, station: 'Fair', cents: 6000),
      _fill(300, 10, station: 'Fair', cents: 1900),
    ]);
    expect(stats.first.name, 'Fair');
    expect(stats.first.averagePrice, 1.58);
    expect(stats.first.latestPrice, 1.9);
  });

  group('odometer', () {
    final readings = readingsOf(
      vehicleId: 'v',
      fills: [_fill(500, 30), _fill(900, 30)],
      records: const [],
      trips: const [],
    );

    test('readings may not run backwards in time', () {
      Reading? check(int day, int odometer, {String? ignore}) =>
          conflictingReading(
            readings: readings,
            date: DateTime(2026, 1, day),
            odometer: odometer,
            ignoreId: ignore,
          );
      expect(check(8, 700), isNull);
      expect(check(8, 950)!.odometer, 900);
      expect(check(12, 850)!.odometer, 900);
      expect(check(12, 850, ignore: '900'), isNull);
      // Same-day readings can be entered in any order.
      expect(check(6, 480), isNull);
    });

    test('daily distance needs at least a week of data', () {
      final now = DateTime(2026, 1, 20);
      expect(kmPerDay(readings, now), 0);
      final longer = [
        ...readings,
        (id: 'x', date: DateTime(2026, 1, 16), odometer: 1500),
      ];
      expect(kmPerDay(longer, now), 100);
    });
  });

  group('service', () {
    final task = ServiceTask(
      id: 't',
      vehicleId: 'v',
      title: 'Oil',
      intervalKm: 10000,
      intervalMonths: 12,
      lastOdometer: 20000,
      lastDate: DateTime(2026, 1, 10),
    );
    ServiceStatus at(int odometer, DateTime now) =>
        ServiceStatus(task, odometer: odometer, now: now);

    test('whichever limit comes first decides', () {
      expect(at(25000, DateTime(2026, 6)).urgency, ServiceUrgency.fine);
      expect(at(29100, DateTime(2026, 6)).urgency, ServiceUrgency.soon);
      expect(at(30000, DateTime(2026, 6)).urgency, ServiceUrgency.overdue);
      expect(at(21000, DateTime(2027, 1, 10)).urgency, ServiceUrgency.overdue);
      expect(at(25000, DateTime(2026, 6)).wear, 0.5);
    });

    test('predicts the due day from the driving pace', () {
      final now = DateTime(2026, 6);
      expect(at(29000, now).expectedOn(now, 50), DateTime(2026, 6, 21));
      expect(at(21000, now).expectedOn(now, 1), DateTime(2027, 1, 10));
      expect(at(21000, now).expectedOn(now, 0), DateTime(2027, 1, 10));
    });

    test('completing a task restarts both intervals', () {
      final done = task.doneAt(30200, DateTime(2026, 12, 1));
      expect(done.dueOdometer, 40200);
      expect(done.dueDate, DateTime(2027, 12, 1));
    });
  });

  group('trips', () {
    test('overlapping odometer ranges are found', () {
      final trips = [_trip(100, 200)];
      expect(overlappingTrip(trips, 150, 250), isNotNull);
      expect(overlappingTrip(trips, 200, 250), isNull);
    });

    test('only business distance is claimed', () {
      final trips = [
        _trip(100, 200),
        _trip(300, 350, purpose: TripPurpose.private),
      ];
      expect(claimCents(trips, 42), 4200);
      expect(tripsCsv(trips).split('\n')[1], contains('"Home, upstairs"'));
    });
  });

  group('units', () {
    test('convert consumption both ways', () {
      const petrol = FuelType.petrol;
      expect(
        UnitSystem.us.consumptionFromPer100(10, petrol),
        closeTo(23.52, 0.01),
      );
      expect(
        UnitSystem.uk.consumptionFromPer100(10, petrol),
        closeTo(28.25, 0.01),
      );
      expect(UnitSystem.metricPerLitre.consumptionFromPer100(5, petrol), 20);
      expect(UnitSystem.us.volumeUnit(FuelType.electric), 'kWh');
      expect(UnitSystem.us.volumeToLitres(10, FuelType.electric), 10);
    });

    test('price per gallon matches price per litre', () {
      final litre = UnitSystem.us.unitPriceToLitres(
        3.785411784,
        FuelType.petrol,
      );
      expect(litre, closeTo(1, 1e-9));
    });
  });

  group('budget and alerts', () {
    test('warns at 80 percent and after the limit', () {
      expect(budgetLevel(799, 1000), BudgetLevel.fine);
      expect(budgetLevel(800, 1000), BudgetLevel.close);
      expect(budgetLevel(1000, 1000), BudgetLevel.close);
      expect(budgetLevel(1001, 1000), BudgetLevel.over);
      expect(budgetLevel(1001, null), BudgetLevel.none);
    });

    test('a document is valid through its last day', () {
      const vehicle = Vehicle(
        id: 'v',
        name: 'V',
        plate: 'P',
        model: 'M',
        year: 2020,
        startOdometer: 0,
        capacity: 40,
      );
      List<Notice> on(DateTime now) => buildNotices(
        vehicle: vehicle,
        services: const [],
        documents: [
          VehicleDocument(
            id: 'd',
            vehicleId: 'v',
            kind: DocumentKind.insurance,
            number: '1',
            issuer: 'I',
            expiresOn: DateTime(2026, 5, 10),
          ),
        ],
        spentThisMonthCents: 0,
        budgetCents: null,
        warnDays: 30,
        now: now,
      );
      expect(on(DateTime(2026, 5, 10, 23)).single.isUrgent, isFalse);
      expect(on(DateTime(2026, 5, 11)).single.isUrgent, isTrue);
      expect(on(DateTime(2026, 4, 1)), isEmpty);
    });
  });

  testWidgets('logs a fill-up and works out the total', (tester) async {
    await _launch(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await settle(tester);
    await tester.tap(find.text('Fill-up'));
    await settle(tester);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '100');
    await tester.enterText(fields.at(1), '40');
    await tester.enterText(fields.at(2), '1.5');
    await settle(tester);
    expect(find.text('60'), findsOneWidget);
    await tester.enterText(fields.at(4), 'Test Pump');
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.textContaining('You logged'), findsOneWidget);

    await tester.enterText(fields.at(0), '60000');
    await tester.tap(find.text('Save'));
    await settle(tester);
    await tester.tab(1);
    expect(find.text('Test Pump'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('marking a service done clears its reminder', (tester) async {
    await _launch(tester);
    await tester.tap(find.byTooltip('Switch vehicle').first);
    await settle(tester);
    await tester.tap(find.textContaining('GHB 7710').last);
    await settle(tester);
    await tester.tab(2);
    expect(find.text('1 job needs attention'), findsOneWidget);
    await tester.tap(find.text('Mark done').first);
    await settle(tester);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(1), '99000');
    await tester.enterText(fields.at(2), '110');
    await tester.enterText(fields.at(3), 'Dockside Garage');
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.text('All up to date'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
