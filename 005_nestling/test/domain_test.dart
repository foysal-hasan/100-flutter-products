import 'package:nestling/domain/assembly.dart';
import 'package:nestling/domain/cart.dart';
import 'package:nestling/domain/delivery.dart';
import 'package:nestling/domain/floor_plan.dart';
import 'package:nestling/domain/furniture.dart';
import 'package:nestling/domain/home_access.dart';
import 'package:nestling/domain/notice.dart';
import 'package:nestling/domain/order.dart';
import 'package:nestling/domain/samples.dart';

import 'support/test_app.dart';

Furniture _piece(
  String id, {
  FurnitureKind kind = FurnitureKind.sofa,
  int width = 200,
  int depth = 100,
  double price = 500,
  int leadDays = 0,
}) => Furniture(
  id: id,
  name: 'Piece $id',
  room: 'Living room',
  kind: kind,
  price: price,
  material: 'Linen',
  finishes: const {'Moss': '6B7F5E', 'Clay': 'B5694B'},
  widthCm: width,
  depthCm: depth,
  heightCm: 80,
  weightKg: 40,
  leadDays: leadDays,
  assemblyMinutes: 30,
  parcels: const [],
  description: '',
);

RoomPlan _room({List<Placement> placements = const [], double budget = 1000}) =>
    RoomPlan(
      id: 'r',
      name: 'Room',
      widthCm: 400,
      depthCm: 300,
      budget: budget,
      door: const Opening(wall: Wall.bottom, offsetCm: 0, widthCm: 80),
      window: const Opening(wall: Wall.top, offsetCm: 100, widthCm: 100),
      placements: placements,
    );

Placement _at(String piece, double x, double y, {int turns = 0, String? id}) =>
    Placement(
      id: id ?? piece,
      furnitureId: piece,
      finish: 'Moss',
      x: x,
      y: y,
      quarterTurns: turns,
    );

CartLine _line({
  double price = 100,
  int quantity = 1,
  int kg = 10,
  int minutes = 50,
}) => CartLine(
  id: 'a',
  furnitureId: 'a',
  name: 'A',
  finish: 'Moss',
  unitPrice: price,
  weightKg: kg,
  assemblyMinutes: minutes,
  leadDays: 0,
  quantity: quantity,
);

Order _order({double discount = 0}) => Order(
  id: 'o',
  placedAt: DateTime(2026, 3, 2, 10),
  lines: [_line()],
  discount: discount,
  shipping: 19,
  service: 0,
  level: ServiceLevel.room,
  deliveryDay: DateTime(2026, 3, 10),
  window: DeliveryWindow.midday,
  recipient: 'Ana',
  address: 'Here',
);

void main() {
  final sofa = _piece('sofa');
  final table = _piece('table', kind: FurnitureKind.diningTable, width: 120);
  final rug = _piece('rug', kind: FurnitureKind.rug, width: 300, depth: 200);
  final catalog = {
    for (final piece in [sofa, table, rug]) piece.id: piece,
  };

  group('floor plan', () {
    test('turning swaps width and depth', () {
      expect(_at('sofa', 200, 150).footprint(sofa).size, const Size(200, 100));
      expect(
        _at('sofa', 200, 150, turns: 1).footprint(sofa).size,
        const Size(100, 200),
      );
      expect(_at('sofa', 0, 0).copyWith(quarterTurns: 4).quarterTurns, 0);
    });

    test('settling snaps to walls and keeps pieces inside', () {
      final snapped = _room().settle(_at('sofa', 108, 247), sofa);
      expect((snapped.x, snapped.y), (100, 250));
      final inside = _room().settle(_at('sofa', 900, -50), sofa, snaps: false);
      expect((inside.x, inside.y), (300, 50));
      final loose = _room().settle(_at('sofa', 163, 147), sofa);
      expect((loose.x, loose.y), (165, 145));
    });

    test('reports overlaps but lets pieces touch and rugs lie below', () {
      final overlapping = _room(
        placements: [_at('sofa', 200, 50), _at('table', 200, 140)],
      );
      expect(overlapping.issues(catalog).single.message, contains('overlap'));
      final touching = _room(
        placements: [
          _at('sofa', 200, 50),
          _at('table', 200, 150),
          _at('rug', 200, 120),
        ],
      );
      expect(touching.issues(catalog), isEmpty);
    });

    test('reports a blocked door, narrow walkways and oversize pieces', () {
      final door = _room(placements: [_at('sofa', 100, 250)]);
      expect(door.issues(catalog).single.message, contains('blocks the door'));
      final narrow = _room(
        placements: [_at('sofa', 250, 50), _at('table', 250, 190)],
      );
      expect(narrow.issues(catalog).single.message, contains('Only 40 cm'));
      final huge = {'sofa': _piece('sofa', width: 450)};
      expect(
        _room(placements: [_at('sofa', 200, 150)]).issues(huge).single.message,
        contains('too large'),
      );
    });

    test('finds a free spot along a wall, or none', () {
      final spot = _room().findSpot(sofa, 'Moss', catalog, id: 'new')!;
      final room = _room().withPlacement(spot);
      expect(room.issues(catalog), isEmpty);
      final area = spot.footprint(sofa);
      expect(area.top == 0 || area.left == 0, isTrue);
      expect(
        _room().findSpot(
          _piece('x', width: 500, depth: 350),
          'Moss',
          catalog,
          id: 'n',
        ),
        isNull,
      );
    });

    test('budget counts every placement', () {
      final room = _room(
        placements: [
          _at('sofa', 0, 0),
          _at('sofa', 0, 0, id: 'second'),
        ],
      );
      expect(room.spent(catalog), 1000);
      expect(room.without('second').spent(catalog), 500);
    });
  });

  group('home access', () {
    HomeAccess home({
      int door = 80,
      int stairs = 95,
      int floor = 3,
      bool lift = false,
    }) =>
        HomeAccess(doorCm: door, stairsCm: stairs, floor: floor, hasLift: lift);
    const sofaBox = [Parcel(214, 94, 62)];

    test('tilts boxes on their shortest side', () {
      expect(home().check(sofaBox).verdict, FitVerdict.fits);
      expect(home(door: 66).check(sofaBox).verdict, FitVerdict.tight);
      expect(home(door: 60).check(sofaBox).verdict, FitVerdict.blocked);
    });

    test('long boxes must turn on the stairs unless there is a lift', () {
      expect(home(stairs: 80).check(sofaBox).verdict, FitVerdict.blocked);
      expect(
        home(stairs: 80, floor: 0).check(sofaBox).verdict,
        FitVerdict.fits,
      );
    });

    test('heavy orders on high floors need extra hands', () {
      expect(home().carryFee(61), 35);
      expect(home().carryFee(60), 0);
      expect(home(floor: 2).carryFee(90), 0);
      expect(home(lift: true).carryFee(90), 0);
    });
  });

  group('delivery', () {
    test('quote covers weight, service and discount', () {
      expect(Quote.of([_line()]).shipping, 19);
      expect(Quote.of([_line(kg: 26)]).shipping, 49);
      expect(Quote.of([_line(price: 500)]).shipping, 0);
      final full = Quote.of(
        [_line(quantity: 2)],
        level: ServiceLevel.assembly,
        discountRate: promoRate('home10')!,
      );
      expect(full.service, 119);
      expect(full.total, 200 - 20 + 19 + 119);
      expect(promoRate('nope'), isNull);
    });

    test('no vans on Sundays or Saturday evenings', () {
      expect(freeWindows(DateTime(2026, 3, 8), const []), isEmpty);
      expect(freeWindows(DateTime(2026, 3, 7), const []), [
        DeliveryWindow.morning,
        DeliveryWindow.midday,
      ]);
      expect(freeWindows(DateTime(2026, 3, 9), const []), hasLength(3));
    });

    test('full windows and long assemblies are skipped', () {
      final monday = DateTime(2026, 3, 9);
      final calendar = [
        DeliveryDay(
          id: DeliveryDay.idFor(monday),
          fullWindows: const {DeliveryWindow.morning},
        ),
      ];
      expect(freeWindows(monday, calendar, assemblyMinutes: 200), [
        DeliveryWindow.midday,
      ]);
    });

    test('first day waits for the slowest piece', () {
      final days = deliveryDays(
        DateTime(2026, 3, 2, 18),
        const [],
        leadDays: 7,
      );
      expect(days.first, DateTime(2026, 3, 12));
      expect(days.any((d) => d.weekday == DateTime.sunday), isFalse);
      expect(days, hasLength(10));
    });
  });

  group('orders', () {
    test('can change until 48 hours before the window', () {
      final order = _order();
      expect(order.canChange(DateTime(2026, 3, 8, 12)), isTrue);
      expect(order.canChange(DateTime(2026, 3, 8, 12, 1)), isFalse);
    });

    test('stages follow the delivery day', () {
      final order = _order();
      expect(order.stageAt(DateTime(2026, 3, 8, 9)), OrderStage.ready);
      expect(order.stageAt(DateTime(2026, 3, 9, 18)), OrderStage.loaded);
      expect(order.isDeliveredAt(DateTime(2026, 3, 10, 15)), isFalse);
      expect(order.isDeliveredAt(DateTime(2026, 3, 10, 16)), isTrue);
    });

    test('returns last 60 days and share the discount', () {
      final order = _order(discount: 12.5);
      final line = order.lines.first;
      expect(order.canReturn(line, DateTime(2026, 5, 1)), isTrue);
      expect(order.canReturn(line, order.returnBefore), isFalse);
      expect(order.refundFor(line), 87.5);
    });

    test('delivered pieces are owned until returned', () {
      final later = DateTime(2026, 3, 11);
      expect(ownedItems([_order()], later).single.id, 'o_a');
      expect(ownedItems([_order()], DateTime(2026, 3, 9)), isEmpty);
      expect(
        ownedItems([
          _order().copyWith(returnedLineIds: ['a']),
        ], later),
        isEmpty,
      );
    });
  });

  test('swatches are unique per material', () {
    expect(swatchesOf([sofa, table, rug]).map((s) => s.id), [
      'Linen/Clay',
      'Linen/Moss',
    ]);
  });

  test('assembly steps toggle', () {
    const progress = AssemblyProgress(id: 'x', doneSteps: {0});
    expect(progress.toggle(1).doneSteps, {0, 1});
    expect(progress.toggle(0).doneSteps, isEmpty);
  });

  test('filter by width, stock and words', () {
    final pieces = [sofa, table, _piece('slow', leadDays: 14)];
    expect(const FurnitureFilter(maxWidthCm: 150).apply(pieces), [table]);
    expect(const FurnitureFilter(onlyInStock: true).apply(pieces), [
      sofa,
      table,
    ]);
    expect(const FurnitureFilter(query: 'linen sofas').apply(pieces).length, 2);
    expect(
      const FurnitureFilter(sort: FurnitureSort.narrow).apply(pieces).first,
      table,
    );
  });

  test('inbox reminds before the change deadline', () {
    final notices = buildInbox(
      now: DateTime(2026, 3, 7, 13),
      orders: [_order()],
      samples: const [],
      parts: const [],
    );
    expect(
      notices.map((n) => n.title),
      contains('Last day to change your delivery'),
    );
  });
}
