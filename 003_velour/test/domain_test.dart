import 'package:velour/domain/appointment.dart';
import 'package:velour/domain/bag.dart';
import 'package:velour/domain/garment.dart';
import 'package:velour/domain/look.dart';
import 'package:velour/domain/measurements.dart';
import 'package:velour/domain/notice.dart';
import 'package:velour/domain/order.dart';
import 'package:velour/domain/wardrobe.dart';

import 'support/test_app.dart';

final _now = DateTime(2026, 3, 10, 12);

BagLine _line(String id, {double price = 100, bool tailored = false}) =>
    BagLine(
      id: id,
      garmentId: id,
      name: id,
      colour: 'Black',
      size: 'S',
      unitPrice: price,
      isTailored: tailored,
    );

Order _order({
  OrderKind kind = OrderKind.purchase,
  List<BagLine>? lines,
  double discount = 0,
  int daysAgo = 0,
}) => Order(
  id: 'o',
  kind: kind,
  placedAt: _now.subtract(Duration(days: daysAgo)),
  lines: lines ?? [_line('a'), _line('b', price: 300)],
  discount: discount,
  shipping: 0,
  recipient: 'Ana',
  address: 'Here',
);

const _piece = LookPiece(garmentId: 'x', colour: 'Black');

const _stylist = Stylist(
  id: 's',
  name: 'Inès',
  speciality: '',
  bio: '',
  languages: '',
  worksOn: [2],
  busyHours: {
    2: [11],
  },
);

Appointment _appointment(DateTime at, {String id = 'a'}) => Appointment(
  id: id,
  stylistId: 's',
  service: StylingService.edit,
  place: MeetingPlace.salon,
  startsAt: at,
);

void main() {
  group('looks', () {
    test('a dress replaces top and bottom, and the reverse', () {
      final separates = {
        LookSlot.top: _piece,
        LookSlot.bottom: _piece,
        LookSlot.shoes: _piece,
      };
      final dressed = placePiece(separates, LookSlot.dress, _piece);
      expect(dressed.keys, {LookSlot.shoes, LookSlot.dress});
      final back = placePiece(dressed, LookSlot.top, _piece);
      expect(back.keys, {LookSlot.shoes, LookSlot.top});
    });

    test('says what is missing', () {
      expect(missingFrom(const {}), 'Start with a dress or a top');
      expect(missingFrom(const {LookSlot.top: _piece}), 'Add a bottom');
      expect(missingFrom(const {LookSlot.dress: _piece}), 'Add shoes');
      expect(
        missingFrom(const {LookSlot.dress: _piece, LookSlot.shoes: _piece}),
        isNull,
      );
    });

    test('judges colour harmony', () {
      const black = 0xFF111111;
      const red = 0xFFC02020;
      const orange = 0xFFC06020;
      const green = 0xFF20C040;
      expect(harmonyOf([black, 0xFFF5F2EA]), Harmony.tonal);
      expect(harmonyOf([black, red]), Harmony.accent);
      expect(harmonyOf([red, orange]), Harmony.balanced);
      expect(harmonyOf([red, orange, green]), Harmony.busy);
    });
  });

  group('bag', () {
    test('tailoring is charged but not discounted', () {
      final summary = BagSummary.of([
        _line('a', price: 200, tailored: true),
      ], discountRate: 0.1);
      expect(summary.subtotal, 245);
      expect(summary.discount, 20);
      expect(summary.shipping, 25);
      expect(summary.total, 250);
    });

    test('delivery is free from 400', () {
      expect(BagSummary.of([_line('a', price: 400)]).shipping, 0);
      expect(BagSummary.of(const []).total, 0);
      expect(promoRate(' atelier '), 0.10);
      expect(promoRate('nope'), isNull);
    });

    test('colours share the stock of a size', () {
      const garment = Garment(
        id: 'a',
        name: 'A',
        collection: '',
        cut: GarmentCut.knit,
        price: 1,
        colours: {'Black': '000000'},
        stock: {'S': 1, 'M': 0},
        headline: '',
        description: '',
        fabric: '',
        care: [],
      );
      final one = _line('a');
      expect(lineProblem(one, [one], garment), isNull);
      expect(lineProblem(one, [one, one], garment), 'Only 1 left in S');
      expect(lineProblem(one, [one], null), 'No longer available');
    });
  });

  group('trial box', () {
    test('holds four pieces, no tailoring, one at a time', () {
      final five = [for (var i = 0; i < 5; i++) _line('$i')];
      expect(trialProblem(five, const [], _now), contains('up to 4'));
      expect(
        trialProblem([_line('a', tailored: true)], const [], _now),
        contains('Tailored'),
      );
      final open = _order(kind: OrderKind.trial, daysAgo: 3);
      expect(trialProblem([_line('a')], [open], _now), isNotNull);
      final settled = open.copyWith(returnedAt: _now);
      expect(trialProblem([_line('a')], [settled], _now), isNull);
    });

    test('charges kept pieces only after the decision', () {
      final box = _order(kind: OrderKind.trial, daysAgo: 3);
      expect(box.trialPhaseAt(_now), TrialPhase.deciding);
      expect(box.chargedAt(_now), 0);
      final decided = box.copyWith(returnedLineIds: ['b'], returnedAt: _now);
      expect(decided.chargedAt(_now), 100);
    });

    test('silence keeps everything', () {
      final box = _order(kind: OrderKind.trial, daysAgo: 9);
      expect(box.trialPhaseAt(_now), TrialPhase.settled);
      expect(box.chargedAt(_now), 400);
    });
  });

  group('purchases', () {
    test('tailoring shortens the time to cancel', () {
      final plain = _order();
      final tailored = _order(lines: [_line('a', tailored: true)]);
      final later = _now.add(const Duration(hours: 3));
      expect(plain.canCancel(later), isTrue);
      expect(tailored.canCancel(later), isFalse);
      expect(plain.canCancel(_now.add(const Duration(hours: 12))), isFalse);
    });

    test('returns take 14 days and exclude tailored pieces', () {
      final lines = [_line('a', tailored: true), _line('b')];
      final order = _order(lines: lines, daysAgo: 5);
      expect(order.returnable(_now).map((l) => l.id), ['b']);
      expect(_order(daysAgo: 16).returnable(_now), isEmpty);
      expect(order.copyWith(returnedAt: _now).returnable(_now), isEmpty);
    });

    test('refund shares the discount by price', () {
      final order = _order(discount: 40, daysAgo: 5);
      expect(order.valueOf(['a']), 90);
      expect(order.valueOf(['b']), 270);
    });
  });

  group('wardrobe', () {
    test('counts delivered and kept pieces', () {
      final orders = [
        _order(daysAgo: 5).copyWith(returnedLineIds: ['b'], returnedAt: _now),
      ];
      final items = wardrobeOf(orders, [
        Wear(id: 'w1', itemId: 'a|Black', day: DateTime(2026, 3, 9)),
        Wear(id: 'w2', itemId: 'a|Black', day: DateTime(2026, 3, 8)),
        Wear(id: 'w3', itemId: 'a|Black', day: DateTime(2026, 3, 7)),
      ], _now);
      expect(items.single.id, 'a|Black');
      expect(items.single.costPerWear, 33.33);
      expect(items.single.wears.first, DateTime(2026, 3, 9));
    });

    test('ignores parcels on the way and open trials', () {
      expect(wardrobeOf([_order()], const [], _now), isEmpty);
      final trial = _order(kind: OrderKind.trial, daysAgo: 3);
      expect(wardrobeOf([trial], const [], _now), isEmpty);
    });

    test('forgotten pieces rest since purchase or last wear', () {
      final items = wardrobeOf(
        [_order(daysAgo: 60)],
        [Wear(id: 'w', itemId: 'a|Black', day: DateTime(2026, 3, 1))],
        _now,
      );
      expect(forgotten(items, _now).map((i) => i.id), ['b|Black']);
    });
  });

  test('size follows the widest measurement for the cut', () {
    const body = Measurements(bust: 86, waist: 73, hip: 95, shoe: 39);
    expect(body.sizeFor(GarmentCut.coat), 'S');
    expect(body.sizeFor(GarmentCut.trousers), 'M');
    expect(body.sizeFor(GarmentCut.dress), 'M');
    expect(body.sizeFor(GarmentCut.boots), '39');
    expect(body.sizeFor(GarmentCut.bag), isNull);
    const tall = Measurements(bust: 120, waist: 73, hip: 95, shoe: 39);
    expect(tall.sizeFor(GarmentCut.coat), isNull);
  });

  group('appointments', () {
    List<DateTime> slots({
      List<Appointment> booked = const [],
      StylingService service = StylingService.edit,
      DateTime? day,
      String? movingId,
    }) => freeSlots(
      stylist: _stylist,
      day: day ?? DateTime(2026, 3, 17),
      service: service,
      booked: booked,
      now: _now,
      movingId: movingId,
    );

    test('skip closed days, taken hours and late starts', () {
      expect(slots(day: DateTime(2026, 3, 18)), isEmpty);
      final times = slots().map(Fmt.time);
      expect(times, contains('10:00'));
      expect(times, isNot(contains('10:30')), reason: 'runs into 11:00');
      expect(times, isNot(contains('11:30')));
      expect(times.last, '17:00');
      expect(slots(service: StylingService.occasion).last.hour, 16);
    });

    test('skip own bookings unless moving them', () {
      final booked = [_appointment(DateTime(2026, 3, 17, 14))];
      expect(slots(booked: booked).map(Fmt.time), isNot(contains('14:00')));
      expect(
        slots(booked: booked, movingId: 'a').map(Fmt.time),
        contains('14:00'),
      );
    });

    test('change until exactly a day before', () {
      final appointment = _appointment(_now.add(const Duration(hours: 24)));
      expect(appointment.canChange(_now), isTrue);
      expect(
        appointment.canChange(_now.add(const Duration(minutes: 1))),
        isFalse,
      );
      expect(appointment.cancelled(_now).isUpcoming(_now), isFalse);
    });
  });

  test('inbox warns before a trial is charged', () {
    final notices = buildInbox(
      now: _now,
      orders: [_order(kind: OrderKind.trial, daysAgo: 8)],
      appointments: [_appointment(_now.add(const Duration(days: 2)))],
      stylists: const [_stylist],
    );
    expect(notices.map((n) => n.title), contains('Two days left to decide'));
    expect(notices.any((n) => n.kind == NoticeKind.appointment), isTrue);
  });
}
