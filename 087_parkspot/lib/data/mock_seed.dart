import 'package:parkspot/core/core.dart';

import '../domain/booking.dart';
import '../domain/lot.dart';
import '../domain/pricing.dart';
import '../domain/session.dart';
import '../domain/vehicle.dart';
import '../domain/wallet.dart';
import 'mappers.dart';
import 'seed_lots.dart';

const _hatch = 'KLM 4821';
const _estate = 'RVT 0937';
const _van = 'BDJ 6610';

const _vehicles = [
  Vehicle(
    id: 'v1',
    name: 'Blue hatchback',
    plate: _hatch,
    isElectric: true,
    isDefault: true,
  ),
  Vehicle(
    id: 'v2',
    name: 'Family estate',
    plate: _estate,
    kind: VehicleKind.estate,
    colorValue: 0xFF7F8A99,
    hasBadge: true,
  ),
  Vehicle(
    id: 'v3',
    name: 'Workshop van',
    plate: _van,
    kind: VehicleKind.van,
    colorValue: 0xFFD9480F,
  ),
];

ParkingLot _lot(String id) => seedLots.firstWhere((lot) => lot.id == id);

/// Days ago, hour, minutes parked, car park, bay and plate.
const _visits = [
  (1, 9, 95, 'linden', 7, _hatch),
  (2, 18, 130, 'harbor', 9, _hatch),
  (4, 11, 42, 'market', 7, _estate),
  (6, 8, 540, 'linden', 14, _hatch),
  (8, 14, 75, 'museum', 13, _estate),
  (9, 19, 160, 'arena', 40, _estate),
  (11, 10, 60, 'linden', 31, _hatch),
  (13, 19, 180, 'harbor', 16, _hatch),
  (16, 12, 35, 'market', 17, _van),
  (20, 9, 250, 'linden', 20, _hatch),
  (24, 16, 110, 'tannery', 5, _hatch),
  (29, 13, 85, 'college', 9, _van),
  (34, 8, 510, 'linden', 11, _hatch),
  (41, 18, 145, 'harbor', 23, _estate),
  (47, 10, 90, 'museum', 15, _estate),
  (55, 9, 480, 'north', 12, _hatch),
  (63, 20, 200, 'arena', 22, _estate),
  (72, 11, 50, 'market', 22, _hatch),
  (80, 7, 610, 'north', 9, _hatch),
  (94, 15, 120, 'tannery', 14, _van),
  (103, 9, 300, 'linden', 22, _hatch),
  (117, 12, 70, 'college', 16, _van),
  (128, 18, 155, 'harbor', 24, _estate),
  (142, 10, 105, 'museum', 28, _hatch),
];

List<ParkingSession> _sessions(DateTime now) => [
  ParkingSession(
    id: 'live',
    lotId: 'harbor',
    lotName: 'Harbor Yard',
    bay: 4,
    plate: _hatch,
    hourlyCents: 400,
    dailyCapCents: 2800,
    start: now.subtract(const Duration(minutes: 47)),
    plannedEnd: now.add(const Duration(minutes: 73)),
    note: 'Row A, facing the water',
  ),
  for (final (i, (days, hour, minutes, lotId, bay, plate)) in _visits.indexed)
    _visit(now, i, days, hour, minutes, _lot(lotId), bay, plate),
];

ParkingSession _visit(
  DateTime now,
  int index,
  int days,
  int hour,
  int minutes,
  ParkingLot lot,
  int bay,
  String plate,
) {
  final start = DateTime(now.year, now.month, now.day - days, hour, 10);
  final hasPass = lot.id == 'linden' && plate == _hatch && days <= 26;
  final price = hasPass
      ? 0
      : parkingCents(
          Duration(minutes: minutes),
          hourlyCents: lot.hourlyCents,
          dailyCapCents: lot.dailyCapCents,
        );
  final isWallet = days <= 60;
  return ParkingSession(
    id: 's${index + 1}',
    lotId: lot.id,
    lotName: lot.name,
    bay: bay,
    plate: plate,
    hourlyCents: lot.hourlyCents,
    dailyCapCents: lot.dailyCapCents,
    start: start,
    end: start.add(Duration(minutes: minutes)),
    hasPass: hasPass,
    walletCents: isWallet ? price : 0,
    cardCents: isWallet ? 0 : price,
    cardLabel: isWallet || price == 0 ? '' : 'Card ending 4242',
  );
}

List<Booking> _bookings(DateTime now) {
  DateTime at(int days, int hour) =>
      DateTime(now.year, now.month, now.day + days, hour);
  Booking book(
    String id,
    String lotId,
    int bay,
    String plate,
    DateTime start,
    int hours, {
    BookingStatus status = BookingStatus.confirmed,
    bool isRefunded = false,
  }) {
    final lot = _lot(lotId);
    final price = parkingCents(
      Duration(hours: hours),
      hourlyCents: lot.hourlyCents,
      dailyCapCents: lot.dailyCapCents,
    );
    return Booking(
      id: id,
      lotId: lotId,
      lotName: lot.name,
      bay: bay,
      plate: plate,
      start: start,
      end: start.add(Duration(hours: hours)),
      paidCents: price,
      status: status,
      refundedCents: isRefunded ? price : 0,
    );
  }

  return [
    book('b1', 'museum', 26, _estate, at(1, 10), 3),
    book('b2', 'arena', 30, _estate, at(5, 18), 4),
    book('b3', 'north', 14, _hatch, at(9, 8), 9),
    book(
      'b4',
      'tannery',
      5,
      _hatch,
      at(-3, 12),
      2,
      status: BookingStatus.cancelled,
      isRefunded: true,
    ),
    book('b5', 'harbor', 9, _hatch, at(-2, 18), 2, status: BookingStatus.used),
    book('b6', 'college', 8, _van, at(-12, 9), 2),
  ];
}

List<WalletEntry> _wallet(DateTime now) {
  final charges = [
    for (final s in _sessions(now))
      if (s.walletCents > 0)
        WalletEntry(
          id: 'w-${s.id}',
          kind: WalletEntryKind.parking,
          amountCents: -s.walletCents,
          at: s.end!,
          detail: s.lotName,
          referenceId: s.id,
        ),
    for (final b in _bookings(now))
      if (b.start.isAfter(now))
        WalletEntry(
          id: 'w-${b.id}',
          kind: WalletEntryKind.booking,
          amountCents: -b.paidCents,
          at: now.subtract(Duration(hours: 30 + b.duration.inHours)),
          detail: b.lotName,
          referenceId: b.id,
        ),
  ];
  // Enough $25 top-ups to leave a small positive balance.
  final count = -walletBalance(charges) ~/ 2500 + 1;
  return [
    ...charges,
    for (var i = 0; i < count; i++)
      WalletEntry(
        id: 'w-top$i',
        kind: WalletEntryKind.topUp,
        amountCents: 2500,
        at: DateTime(now.year, now.month, now.day - 1 - i * 9, 8, 24),
        detail: 'Card ending 4242',
      ),
  ];
}

/// Card number endings, holders and months until expiry.
List<PaymentCard> _cards(DateTime now) => [
  PaymentCard(
    id: 'c1',
    holder: 'Alex Morgan',
    last4: '4242',
    expiryMonth: 8,
    expiryYear: now.year + 2,
    isDefault: true,
  ),
  PaymentCard(
    id: 'c2',
    holder: 'Alex Morgan',
    last4: '1881',
    expiryMonth: now.month,
    expiryYear: now.year,
  ),
];

List<ParkingPass> _passes(DateTime now) => [
  ParkingPass(
    id: 'pass1',
    lotId: 'linden',
    lotName: 'Linden Garage',
    plate: _hatch,
    from: DateTime(now.year, now.month, now.day - 26),
    until: DateTime(now.year, now.month, now.day + 5),
    priceCents: 11900,
  ),
];

/// Car park, author, rating, days ago and text.
const _reviews = [
  ('linden', 'Odette Marsh', 5, 3, 'Lift works, bays are wide, never full.'),
  (
    'linden',
    'Tomas Riel',
    4,
    12,
    'Good value. The exit queue is slow at 17:00.',
  ),
  ('linden', 'Hana Brook', 4, 30, 'Clean toilets and plenty of light.'),
  ('harbor', 'Silas Venn', 4, 5, 'Right by the water. Charging was quick.'),
  ('harbor', 'Priya Lodge', 3, 19, 'Open air, so bring a coat in winter.'),
  ('harbor', 'Marco Tell', 5, 44, 'Found a bay on a Friday night.'),
  ('market', 'Ines Calder', 3, 2, 'Handy but pricey, and low ceilings.'),
  ('market', 'Boyd Farrow', 2, 21, 'Tight ramps. Scraped a wheel.'),
  ('museum', 'Lena Frost', 5, 8, 'Staff helped me with the ticket machine.'),
  ('museum', 'Yusuf Adair', 4, 26, 'Quiet on weekdays, four charging bays.'),
  ('north', 'Greta Sole', 4, 6, 'Two minutes from the platforms.'),
  ('north', 'Ravi Holm', 4, 33, 'Covered and easy to drive into.'),
  ('arena', 'Cleo Banks', 3, 9, 'Cheap, though it takes ages after a match.'),
  ('college', 'Dana Wick', 4, 15, 'Cheapest in town if you walk a little.'),
  ('tannery', 'Arlo Finch', 5, 11, 'Small and calm. Great for the riverside.'),
];

MockSeed _build() {
  final now = DateTime.now();
  return {
    'lots': seedLots.map(lotToJson).toList(),
    'vehicles': _vehicles.map(vehicleToJson).toList(),
    'sessions': _sessions(now).map(sessionToJson).toList(),
    'bookings': _bookings(now).map(bookingToJson).toList(),
    'wallet_entries': _wallet(now).map(entryToJson).toList(),
    'cards': _cards(now).map(cardToJson).toList(),
    'passes': _passes(now).map(passToJson).toList(),
    'reviews': [
      for (final (i, (lotId, author, rating, days, text)) in _reviews.indexed)
        reviewToJson(
          Review(
            id: 'r${i + 1}',
            lotId: lotId,
            author: author,
            rating: rating,
            text: text,
            at: now.subtract(Duration(days: days)),
          ),
        ),
    ],
  };
}

final MockSeed mockSeed = _build();
