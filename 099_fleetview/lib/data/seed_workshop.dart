import '../domain/fuel.dart';
import '../domain/workshop.dart';
import 'seed_time.dart';
import 'seed_vehicles.dart';

List<WorkOrder> seedOrders() => [
  WorkOrder(
    id: '512',
    vehicleId: 'v4',
    title: 'Worn brake pads and 15,000 km service',
    createdAt: ago(days: 3),
    isService: true,
    grounds: true,
    status: OrderStatus.working,
    approvedBy: 'Alex Morgan',
    dueOn: ahead(days: 1),
    note: 'Squeal reported on the front left. Order discs if under 24 mm.',
    lines: const [
      CostLine('Brake pads and discs', 34800),
      CostLine('Oil, filters', 9600),
      CostLine('Labour, 3.5 h', 26250, isLabour: true),
    ],
  ),
  WorkOrder(
    id: '513',
    vehicleId: 'v7',
    title: 'Cooling unit loses pressure',
    createdAt: ago(days: 1),
    status: OrderStatus.scheduled,
    dueOn: ahead(days: 2),
    lines: const [CostLine('Leak test and refill', 18500)],
  ),
  WorkOrder(
    id: '514',
    vehicleId: 'v2',
    title: 'Replace four drive tyres',
    createdAt: ago(hours: 7),
    note: 'Tread at 3.2 mm. Legal, but not for winter.',
    lines: const [
      CostLine('Four 315/80 tyres', 148000),
      CostLine('Fitting and balancing', 16000, isLabour: true),
    ],
  ),
  for (final (i, (vehicle, title, days, parts, labour, service)) in const [
    ('v1', '75,000 km service', 200, 21400, 18750, true),
    ('v6', '105,000 km service', 90, 24800, 22500, true),
    ('v3', 'New battery', 48, 14900, 3750, false),
    ('v10', 'Door sensor', 75, 6200, 7500, false),
    ('v8', 'Hydraulic hose', 33, 11800, 9400, false),
    ('v5', 'Windscreen chip', 17, 0, 8900, false),
    ('v9', '15,000 km service', 20, 12600, 11250, true),
    ('v7', 'Tail lift repair', 118, 42600, 30000, false),
  ].indexed)
    WorkOrder(
      id: '${511 - i}',
      vehicleId: vehicle,
      title: title,
      createdAt: ago(days: days + 4),
      isService: service,
      status: OrderStatus.done,
      approvedBy: parts + labour > 50000 ? 'Alex Morgan' : '',
      doneAt: ago(days: days),
      lines: [
        if (parts > 0) CostLine('Parts', parts),
        CostLine('Labour', labour, isLabour: true),
      ],
    ),
];

List<FuelLog> seedFuel() {
  final logs = <FuelLog>[];
  for (final (i, v) in vehicleRows.indexed) {
    final heavy = v.$11 > 200;
    // Fills walk back from the current odometer.
    var km = v.$7 - 120;
    for (var n = 0; n < 10; n++) {
      final step = heavy ? 780 + (i * 37 + n * 53) % 160 : 520 + (n * 41) % 130;
      final rate = (heavy ? 27.5 : 9.4) + (i + n) % 4 * 0.5;
      final spike = i == 7 && n == 1 ? 1.45 : 1.0;
      final litres = (step * rate / 100 * spike * 10).round() / 10;
      logs.add(
        FuelLog(
          id: 'f$i-$n',
          vehicleId: 'v${i + 1}',
          date: ago(days: 2 + i % 5 + n * 22, hours: i),
          litres: litres,
          cents: (litres * (158 + (n * 3 + i) % 9)).round(),
          odometer: km,
        ),
      );
      km -= step;
    }
  }
  return logs..sort((a, b) => b.date.compareTo(a.date));
}
