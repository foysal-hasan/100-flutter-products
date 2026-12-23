import 'dart:math' as math;

import 'package:tablevine/core/core.dart' show DateOnly, Equatable;

import 'booking.dart';
import 'venue.dart';

/// A bookable time with the areas that still have a fitting table.
class TableSlot extends Equatable {
  const TableSlot(this.time, this.areas);

  final DateTime time;
  final List<SeatingArea> areas;

  @override
  List<Object?> get props => [time, areas];
}

/// How long a table is held. Bigger parties stay longer.
int sittingMinutes(int party) => party <= 2
    ? 105
    : party <= 4
    ? 120
    : 150;

/// Half-hour arrival times of a day: lunch from 12:00 to 14:00 where served,
/// dinner from 17:30 to 21:30.
List<DateTime> serviceTimes(Venue venue, DateTime day) => venue.isOpenOn(day)
    ? [
        if (venue.servesLunch)
          for (var i = 0; i < 5; i++)
            DateTime(day.year, day.month, day.day, 12, i * 30),
        for (var i = 0; i < 9; i++)
          DateTime(day.year, day.month, day.day, 17, 30 + i * 30),
      ]
    : const [];

/// Restaurants keep some tables back and release them this long before.
const releaseWindow = Duration(hours: 48);

/// Bookable times on [day] for [party] people.
///
/// A table fits when it has enough seats and at most two spare ones. It is free
/// when nobody else sits there during the whole sitting. [bookings] are the
/// user's own; at this venue they occupy a table too. [editingId] is ignored so
/// a booking can keep its own time.
List<TableSlot> availableSlots({
  required Venue venue,
  required DateTime day,
  required int party,
  required DateTime now,
  Iterable<Booking> bookings = const [],
  String? editingId,
}) {
  if (party < 1 || party > venue.maxParty) return const [];
  final length = sittingMinutes(party);
  final mine = bookings.where(
    (b) => b.id != editingId && !b.isCancelled && b.venueId == venue.id,
  );
  final slots = <TableSlot>[];
  for (final time in serviceTimes(venue, day)) {
    if (!time.isAfter(now)) continue;
    final released = time.difference(now) <= releaseWindow;
    final open = [
      for (final area in venue.seating)
        if (_freeTables(venue, area, time, length, party, released) >
            mine
                .where((b) => b.area == area.name && b.overlaps(time, length))
                .length)
          area,
    ];
    if (open.isNotEmpty) slots.add(TableSlot(time, open));
  }
  return slots;
}

int _freeTables(
  Venue venue,
  SeatingArea area,
  DateTime time,
  int length,
  int party,
  bool released,
) {
  var free = 0;
  for (final (i, seats) in area.tables.indexed) {
    if (seats < party || seats > party + 2) continue;
    final table = _tableDay(venue, area, i, time.dateOnly);
    if (table.isHeldBack && !released) continue;
    final end = time.add(Duration(minutes: length));
    final taken = table.sittings.any(
      (s) => s.$1.isBefore(end) && s.$2.isAfter(time),
    );
    if (!taken) free++;
  }
  return free;
}

/// Demo occupancy by other guests. It depends only on the venue, table and day,
/// so it stays stable. A real backend would return it instead.
({bool isHeldBack, List<(DateTime, DateTime)> sittings}) _tableDay(
  Venue venue,
  SeatingArea area,
  int table,
  DateTime day,
) {
  final seed =
      '${venue.id}/${area.name}/$table/${day.year}-${day.month}-${day.day}'
          .codeUnits
          .fold<int>(17, (hash, c) => (hash * 31 + c) & 0x3fffffff);
  final random = math.Random(seed);
  final isWeekend = day.weekday >= DateTime.friday;
  final load =
      (isWeekend ? 0.8 : 0.7) + (venue.rating - 4.4).clamp(0.0, 0.6) * 0.5;
  final sittings = <(DateTime, DateTime)>[];
  void fill(int hour, int minute, int slots) {
    var start = random.nextInt(3);
    while (start < slots) {
      if (random.nextDouble() < load) {
        final from = DateTime(
          day.year,
          day.month,
          day.day,
          hour,
          minute + start * 30,
        );
        sittings.add((from, from.add(const Duration(minutes: 105))));
      }
      start += 4 + random.nextInt(2);
    }
  }

  fill(12, 0, 5);
  fill(17, 30, 9);
  return (isHeldBack: random.nextDouble() < 0.3, sittings: sittings);
}

/// The [count] offered times closest to [target].
List<TableSlot> closestSlots(
  List<TableSlot> slots,
  DateTime target, {
  int count = 3,
}) {
  final sorted = [...slots]
    ..sort(
      (a, b) => a.time
          .difference(target)
          .abs()
          .compareTo(b.time.difference(target).abs()),
    );
  return sorted.take(count).toList()..sort((a, b) => a.time.compareTo(b.time));
}

/// The next [count] calendar days starting with today.
List<DateTime> bookingDays(DateTime now, {int count = 28}) => [
  for (var i = 0; i < count; i++) DateTime(now.year, now.month, now.day + i),
];
