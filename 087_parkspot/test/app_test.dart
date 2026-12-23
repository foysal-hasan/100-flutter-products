import 'package:parkspot/app.dart';
import 'package:parkspot/data/mock_seed.dart';
import 'package:parkspot/data/seed_lots.dart';
import 'package:parkspot/domain/booking.dart';
import 'package:parkspot/domain/insights.dart';
import 'package:parkspot/domain/lot.dart';
import 'package:parkspot/domain/notice.dart';
import 'package:parkspot/domain/pricing.dart';
import 'package:parkspot/domain/session.dart';
import 'package:parkspot/domain/vehicle.dart';
import 'package:parkspot/domain/wallet.dart';

import 'support/test_app.dart';

ParkingLot _lot(String id) => seedLots.firstWhere((l) => l.id == id);

const _petrol = Vehicle(id: 'p', name: 'Petrol', plate: 'AAA 111');
const _electric = Vehicle(
  id: 'e',
  name: 'Electric',
  plate: 'EEE 222',
  isElectric: true,
);

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(390 * 2, 844 * 2)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'parkspot',
    seed: mockSeed,
    app: (s) => ParkSpotApp(services: s),
  );
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  smokeTest(
    name: 'parkspot',
    seed: mockSeed,
    app: (s) => ParkSpotApp(services: s),
  );

  group('tariff', () {
    int cost(Duration d) =>
        parkingCents(d, hourlyCents: 400, dailyCapCents: 2800);

    test('bills every started quarter hour', () {
      expect(cost(Duration.zero), 100);
      expect(cost(const Duration(minutes: 15)), 100);
      expect(cost(const Duration(minutes: 15, seconds: 1)), 200);
    });

    test('caps the price per day', () {
      expect(cost(const Duration(hours: 10)), 2800);
      expect(cost(const Duration(hours: 24)), 2800);
      expect(cost(const Duration(hours: 25)), 3200);
    });

    test('rounds quarter prices to whole cents', () {
      expect(
        parkingCents(
          const Duration(minutes: 15),
          hourlyCents: 350,
          dailyCapCents: 9999,
        ),
        88,
      );
    });

    test('refunds shrink as the booking approaches', () {
      final start = DateTime(2026, 5, 4, 12);
      int refund(int minutesBefore) => refundCents(
        paidCents: 1001,
        start: start,
        now: start.subtract(Duration(minutes: minutesBefore)),
      );
      expect(refund(60), 1001);
      expect(refund(59), 501);
      expect(refund(0), 0);
    });

    test('splits a payment between wallet and card', () {
      expect(splitPayment(1200, balanceCents: 500, walletFirst: true), (
        walletCents: 500,
        cardCents: 700,
      ));
      expect(splitPayment(1200, balanceCents: 5000, walletFirst: false), (
        walletCents: 0,
        cardCents: 1200,
      ));
    });
  });

  group('car parks', () {
    test('opening hours include the closing minute', () {
      final linden = _lot('linden');
      expect(linden.isOpenAt(DateTime(2026, 5, 4, 5, 59)), isFalse);
      expect(linden.isOpenAt(DateTime(2026, 5, 4, 23, 59)), isTrue);
      expect(_lot('harbor').isOpenAt(DateTime(2026, 5, 4, 3)), isTrue);
    });

    test('suggests a charging bay only to electric cars', () {
      final harbor = _lot('harbor');
      expect(harbor.suggestBay(_electric), 4);
      final bay = harbor.suggestBay(_petrol)!;
      expect(harbor.evBays, isNot(contains(bay)));
      expect(harbor.occupied, isNot(contains(bay)));
      expect(harbor.bayRestriction(4, _petrol), isNotNull);
      expect(harbor.bayRestriction(18, _electric), contains('badge'));
    });

    test('labels bays with their level', () {
      expect(ParkingLot.bayLabel(8), 'B3');
      expect(ParkingLot.bayLabel(32), 'L2-B3');
    });
  });

  group('bookings', () {
    final now = DateTime(2026, 5, 4, 9);
    final held = Booking(
      id: 'b',
      lotId: 'harbor',
      lotName: 'Harbor Yard',
      bay: 1,
      plate: _petrol.plate,
      start: DateTime(2026, 5, 4, 12),
      end: DateTime(2026, 5, 4, 14),
      paidCents: 800,
    );
    String? check({
      required int from,
      required int to,
      int bay = 6,
      Vehicle vehicle = _petrol,
      String lot = 'harbor',
    }) => bookingError(
      lot: _lot(lot),
      vehicle: vehicle,
      bay: bay,
      start: DateTime(2026, 5, 4, from),
      end: DateTime(2026, 5, 4, to),
      now: now,
      bookings: [held],
    );

    test('one vehicle cannot be in two places', () {
      expect(check(from: 13, to: 15), contains('already booked'));
      expect(check(from: 14, to: 15), isNull);
    });

    test('a held bay blocks other vehicles only while it overlaps', () {
      expect(check(from: 13, to: 15, bay: 1, vehicle: _electric), isNotNull);
      expect(check(from: 10, to: 12, bay: 1, vehicle: _electric), isNull);
    });

    test('rejects past times, taken bays and closed car parks', () {
      expect(check(from: 8, to: 10), contains('future'));
      expect(check(from: 10, to: 11, bay: 0), contains('taken'));
      expect(
        check(from: 20, to: 23, lot: 'college', bay: 3),
        contains('closed when you leave'),
      );
    });

    test('check-in opens a quarter hour early', () {
      expect(held.canCheckInAt(DateTime(2026, 5, 4, 11, 44)), isFalse);
      expect(held.canCheckInAt(DateTime(2026, 5, 4, 11, 45)), isTrue);
      expect(held.isMissedAt(DateTime(2026, 5, 4, 14)), isTrue);
    });
  });

  group('sessions', () {
    ParkingSession session({int prepaid = 0, bool hasPass = false}) =>
        ParkingSession(
          id: 's',
          lotId: 'harbor',
          lotName: 'Harbor Yard',
          bay: 1,
          plate: 'AAA 111',
          hourlyCents: 400,
          dailyCapCents: 2800,
          start: DateTime(2026, 5, 4, 12),
          prepaidCents: prepaid,
          hasPass: hasPass,
        );

    test('a booked stay only pays for overtime', () {
      final booked = session(prepaid: 800);
      expect(booked.dueAt(DateTime(2026, 5, 4, 13)), 0);
      expect(booked.dueAt(DateTime(2026, 5, 4, 14, 20)), 200);
      expect(booked.priceAt(DateTime(2026, 5, 4, 13)), 800);
    });

    test('a pass makes the stay free and counts as savings', () {
      final done = session(hasPass: true).finish(
        DateTime(2026, 5, 4, 14),
        split: (walletCents: 0, cardCents: 0),
        cardLabel: '',
      );
      final data = ParkingInsights.of([done, session()]);
      expect(data.visits, 1);
      expect(data.spentCents, 0);
      expect(data.passSavingsCents, 800);
      expect(data.busiestWeekday, DateTime.monday);
    });
  });

  group('payment details', () {
    test('checks card numbers and expiry dates', () {
      expect(isCardNumber('4242 4242 4242 4242'), isTrue);
      expect(isCardNumber('4242 4242 4242 4241'), isFalse);
      expect(parseExpiry('13/28'), isNull);
      expect(parseExpiry('02/28'), (month: 2, year: 2028));
      const card = PaymentCard(
        id: 'c',
        holder: 'A',
        last4: '4242',
        expiryMonth: 2,
        expiryYear: 2028,
      );
      expect(card.isExpiredAt(DateTime(2028, 2, 29)), isFalse);
      expect(card.isExpiredAt(DateTime(2028, 3)), isTrue);
    });

    test('a pass month is clamped to the end of short months', () {
      expect(addMonth(DateTime(2027, 1, 31)), DateTime(2027, 2, 28));
      expect(addMonth(DateTime(2026, 12, 15)), DateTime(2027, 1, 15));
    });

    test('plates are unique regardless of spacing and case', () {
      expect(plateError(' aaa   111', const [_petrol]), isNotNull);
      expect(plateError('bbb 111', const [_petrol]), isNull);
      expect(plateError('!!', const []), isNotNull);
    });
  });

  test('overdue sessions lead the inbox', () {
    final now = DateTime(2026, 5, 4, 15);
    final notices = buildNotices(
      now: now,
      sessions: [
        ParkingSession(
          id: 's',
          lotId: 'harbor',
          lotName: 'Harbor Yard',
          bay: 1,
          plate: 'AAA 111',
          hourlyCents: 400,
          dailyCapCents: 2800,
          start: DateTime(2026, 5, 4, 12),
          plannedEnd: DateTime(2026, 5, 4, 14),
        ),
      ],
      bookings: const [],
      passes: const [],
      cards: const [],
      balanceCents: 100,
      remindBefore: const Duration(minutes: 15),
    );
    expect(notices.map((n) => n.kind), [
      NoticeKind.overdue,
      NoticeKind.balance,
    ]);
  });

  testWidgets('parks, extends and pays for a session', (tester) async {
    await _launch(tester);
    await tester.open(find.text('Northgate Deck'));
    await tester.tap(find.text('Park now'));
    await settle(tester);
    expect(find.text('Estimated price'), findsOneWidget);
    await tester.open(find.text('Start parking'));
    expect(find.text('RVT 0937'), findsOneWidget);
    await tester.tap(find.text('+30 min'));
    await settle(tester);
    await tester.tap(find.text('End session'));
    await settle(tester);
    await tester.tap(find.text('End and pay'));
    await settle(tester);
    expect(find.text('Receipt'), findsOneWidget);
    expect(find.text(r'$0.80'), findsWidgets);
    await _close(tester);
  });

  testWidgets('cancelling a booking refunds the wallet', (tester) async {
    await _launch(tester);
    await tester.tab(1);
    await tester.open(find.text('Arena South'));
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    await tester.tap(find.text('Cancel booking'));
    await settle(tester);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Refunded'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    await tester.tab(3);
    await tester.open(find.text('Refund'));
    expect(find.text('Arena South'), findsOneWidget);
    await _close(tester);
  });
}
