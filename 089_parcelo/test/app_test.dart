import 'package:parcelo/app.dart';
import 'package:parcelo/data/mock_seed.dart';
import 'package:parcelo/domain/barcode.dart';
import 'package:parcelo/domain/carrier.dart';
import 'package:parcelo/domain/claim.dart';
import 'package:parcelo/domain/notice.dart';
import 'package:parcelo/domain/parcel_group.dart';
import 'package:parcelo/domain/quote.dart';
import 'package:parcelo/domain/shipment.dart';
import 'package:parcelo/domain/stats.dart';
import 'package:parcelo/domain/town.dart';

import 'support/test_app.dart';

final _due = DateTime(2026, 3, 4, 18);

Shipment _parcel({
  ShipmentStatus status = ShipmentStatus.registered,
  DateTime? at,
  DateTime? due,
  int value = 10000,
  DropOff dropOff = DropOff.door,
  String note = '',
}) => Shipment(
  id: '1',
  title: 'Box',
  carrier: Carrier.swiftline,
  code: Carrier.swiftline.codeFor(1),
  party: 'Shop',
  origin: 'Port Alder',
  destination: 'Maple Heights',
  eta: due ?? _due,
  valueCents: value,
  dropOff: dropOff,
  dropOffNote: note,
  events: [
    TrackingEvent(
      status: ShipmentStatus.registered,
      place: 'Port Alder',
      time: DateTime(2026, 3, 2, 9),
    ),
    if (status != ShipmentStatus.registered)
      TrackingEvent(
        status: status,
        place: 'Maple Heights',
        time: at ?? DateTime(2026, 3, 4, 9),
      ),
  ],
);

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(390 * 2, 844 * 2)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'parcelo',
    seed: mockSeed,
    app: (s) => ParceloApp(services: s),
  );
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  smokeTest(
    name: 'parcelo',
    seed: mockSeed,
    app: (s) => ParceloApp(services: s),
  );

  group('tracking codes', () {
    test('every carrier recognises only its own codes', () {
      for (final carrier in Carrier.values) {
        for (final serial in [1, 48210337, 99999999]) {
          expect(detectCarrier(carrier.codeFor(serial)), carrier);
        }
      }
      expect(detectCarrier('abc'), isNull);
      expect(detectCarrier('SW1234567!'), isNull);
    });

    test('one wrong digit is reported as a typing error', () {
      final code = Carrier.swiftline.codeFor(48210337);
      final last = int.parse(code[10]);
      final wrong = '${code.substring(0, 10)}${(last + 1) % 10}';
      expect(codeWarning(wrong), contains('Swiftline'));
      expect(codeWarning(code), isNull);
      expect(codeWarning('PX12345678'), isNull);
    });

    test('spaces, dashes and case do not matter', () {
      expect(cleanCode('sw 1234-5678'), 'SW12345678');
    });

    test('barcode symbols have nine elements and three wide ones', () {
      final modules = code39('A1');
      // Four symbols of nine elements with three gaps.
      expect(modules, hasLength(4 * 9 + 3));
      expect(modules.where((m) => m == 3), hasLength(4 * 3));
    });
  });

  group('journey', () {
    test('a parcel to the door ends as delivered', () {
      var parcel = _parcel();
      for (var i = 0; i < 8; i++) {
        parcel = parcel.advance(DateTime(2026, 3, 4, 9));
      }
      expect(parcel.events, hasLength(5));
      expect(parcel.isDelivered, isTrue);
    });

    test('a pickup point is a stop of its own with a deadline', () {
      final parcel = _parcel(
        status: ShipmentStatus.inTransit,
        dropOff: DropOff.pickupPoint,
        note: 'Corner Books',
      ).advance(DateTime(2026, 3, 5, 14));
      expect(parcel.status, ShipmentStatus.atPickup);
      expect(parcel.collectBy, DateTime(2026, 3, 12));
      expect(parcel.isLate(DateTime(2026, 3, 9)), isFalse);
      expect(
        parcel.advance(DateTime(2026, 3, 6)).events.last.detail,
        'Collected at Corner Books',
      );
    });

    test('redirecting a missed delivery puts it back on its way', () {
      final missed = _parcel(status: ShipmentStatus.attempted);
      final next = missed.redirect(
        dropOff: DropOff.neighbour,
        note: 'Ines',
        eta: DateTime(2026, 3, 6, 18),
        now: DateTime(2026, 3, 4, 20),
      );
      expect(next.status, ShipmentStatus.inTransit);
      expect(next.dropOffNote, 'Ines');
      expect(next.eta.day, 6);
    });

    test('instructions are locked once the driver has the parcel', () {
      expect(_parcel().canChangeDropOff, isTrue);
      expect(
        _parcel(status: ShipmentStatus.outForDelivery).canChangeDropOff,
        isFalse,
      );
    });

    test('a parcel is late from the day after it was due', () {
      expect(_parcel().isLate(DateTime(2026, 3, 4, 23, 59)), isFalse);
      expect(_parcel().isLate(DateTime(2026, 3, 5)), isTrue);
    });

    test('groups follow urgency', () {
      final now = DateTime(2026, 3, 4, 12);
      ParcelGroup of(Shipment s) => ParcelGroup.of(s, now);
      expect(of(_parcel(status: ShipmentStatus.attempted)), ParcelGroup.action);
      expect(of(_parcel()), ParcelGroup.today);
      expect(of(_parcel(due: DateTime(2026, 3, 5))), ParcelGroup.tomorrow);
      expect(of(_parcel(due: DateTime(2026, 3, 1))), ParcelGroup.late);
      expect(
        of(_parcel(status: ShipmentStatus.delivered)),
        ParcelGroup.arrived,
      );
    });

    test('finished parcels archive themselves after the chosen time', () {
      final done = _parcel(status: ShipmentStatus.delivered);
      expect(done.isArchivedAt(DateTime(2026, 3, 10), 7), isFalse);
      expect(done.isArchivedAt(DateTime(2026, 3, 11, 9), 7), isTrue);
      expect(done.isArchivedAt(DateTime(2027), null), isFalse);
      expect(_parcel().isArchivedAt(DateTime(2027), 7), isFalse);
    });
  });

  group('postage', () {
    const small = ParcelSize(grams: 1000, length: 30, width: 20, height: 12);

    test('bulky parcels are billed by volume in half kilograms', () {
      expect(small.volumetricGrams, 1440);
      expect(small.billedGrams, 1500);
      const dense = ParcelSize(grams: 2100, length: 10, width: 10, height: 10);
      expect(dense.billedGrams, 2500);
    });

    test('limits cover weight, length and girth', () {
      expect(small.problem, isNull);
      expect(
        const ParcelSize(
          grams: 30001,
          length: 10,
          width: 10,
          height: 10,
        ).problem,
        contains('30 kg'),
      );
      expect(
        const ParcelSize(grams: 500, length: 20, width: 121, height: 5).problem,
        contains('120 cm'),
      );
      expect(
        const ParcelSize(
          grams: 500,
          length: 100,
          width: 60,
          height: 60,
        ).problem,
        contains('girth'),
      );
    });

    test('quotes include zone, insurance and working days', () {
      // Friday 6 March 2026.
      final quotes = quotesFor(
        size: small,
        from: townNamed('Maple Heights'),
        to: townNamed('Stonebridge'),
        valueCents: 15000,
        now: DateTime(2026, 3, 6),
      );
      final economy = quotes.first;
      expect(economy.service, PostService.economy);
      expect(economy.cents, 390 + 165 + 100);
      expect(quotes.last.arrives, DateTime(2026, 3, 9));
    });
  });

  group('claims', () {
    test('a parcel counts as lost a week after its due date', () {
      final parcel = _parcel();
      String? lost(int day) =>
          claimProblem(ClaimKind.lost, parcel, DateTime(2026, 3, day));
      expect(lost(10), contains('11 Mar'));
      expect(lost(11), isNull);
    });

    test('damage can be reported for 14 days', () {
      final parcel = _parcel(status: ShipmentStatus.delivered);
      String? damaged(DateTime now) =>
          claimProblem(ClaimKind.damaged, parcel, now);
      expect(damaged(DateTime(2026, 3, 18, 9)), isNull);
      expect(damaged(DateTime(2026, 3, 19, 9)), isNotNull);
      expect(claimProblem(ClaimKind.lost, parcel, _due), contains('delivered'));
    });

    test('one claim per parcel, unless it was declined', () {
      final parcel = _parcel(status: ShipmentStatus.delivered);
      Claim claim(ClaimStatus status) => Claim(
        id: 'c',
        shipmentId: '1',
        kind: ClaimKind.damaged,
        amountCents: 1,
        description: '',
        status: status,
        createdAt: _due,
      );
      String? check(ClaimStatus status) => claimProblem(
        ClaimKind.damaged,
        parcel,
        _due,
        existing: [claim(status)],
      );
      expect(check(ClaimStatus.reviewing), contains('already'));
      expect(check(ClaimStatus.declined), isNull);
    });
  });

  test('stats rank carriers by punctuality', () {
    final onTime = _parcel(status: ShipmentStatus.delivered);
    final late = _parcel(
      status: ShipmentStatus.delivered,
      at: DateTime(2026, 3, 6, 9),
    );
    final stats = DeliveryStats([onTime, late, _parcel()]);
    expect(stats.onTimeRate, 0.5);
    expect(stats.averageDays, 3);
    expect(carrierRanking([onTime]).single.$1, Carrier.swiftline);
    expect(DeliveryStats([]).onTimeRate, 0);
  });

  test('routine scans can be hidden from the inbox', () {
    final parcel = _parcel(status: ShipmentStatus.inTransit).record(
      TrackingEvent(
        status: ShipmentStatus.attempted,
        place: 'Maple Heights',
        time: DateTime(2026, 3, 4, 15),
      ),
    );
    List<Notice> notices({required bool onlyImportant}) => buildNotices(
      shipments: [parcel],
      claims: const [],
      now: DateTime(2026, 3, 5, 12),
      onlyImportant: onlyImportant,
    );
    expect(notices(onlyImportant: false), hasLength(3));
    expect(notices(onlyImportant: true).map((n) => n.kind), [
      NoticeKind.late,
      NoticeKind.action,
    ]);
  });

  testWidgets('tracks a new parcel by its code', (tester) async {
    await _launch(tester);
    await tester.tap(find.text('Track'));
    await settle(tester);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), Carrier.kestrel.codeFor(5550123));
    await settle(tester);
    expect(find.text('Kestrel Post, code checked'), findsOneWidget);
    await tester.tap(find.text('Start tracking'));
    await settle(tester);
    expect(find.text('Required'), findsWidgets);
    await tester.enterText(fields.at(1), 'Field notes');
    await tester.enterText(fields.at(2), 'Paper Lane');
    await tester.tap(find.text('Start tracking'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'field notes');
    await settle(tester);
    expect(find.text('From Paper Lane'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('collects a parcel from a pickup point', (tester) async {
    await _launch(tester);
    await tester.open(find.text('Espresso grinder'));
    await tester.tap(find.textContaining('Collect it at'));
    await settle(tester);
    await tester.tap(find.text('I have it'));
    await settle(tester);
    expect(find.text('Delivered'), findsOneWidget);
    expect(find.textContaining('Collected at Corner Books'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('buys a label for an address', (tester) async {
    await _launch(tester);
    await tester.tab(2);
    await tester.tap(find.text('Choose a recipient'));
    await settle(tester);
    await tester.tap(find.text('Marta Lindqvist'));
    await settle(tester);
    await tester.enterText(find.byType(TextFormField).first, 'Jigsaw');
    await tester.open(find.textContaining('Buy label,'));
    await tester.tap(find.textContaining('Buy for'));
    await settle(tester);
    expect(find.text('Shipping label'), findsOneWidget);
    expect(find.text('COLDWATER'), findsOneWidget);
    await _close(tester);
  });
}
