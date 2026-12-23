import 'package:skybound/core/core.dart';

import 'fares.dart';

enum SeatPreference { window, aisle, any }

/// Cabin layout, seat prices and seat rules.
abstract final class SeatMap {
  static const columns = ['A', 'B', 'C', 'D', 'E', 'F'];
  static const exitRows = {12, 13};

  static (int, int) rowsOf(CabinClass cabin) => switch (cabin) {
    CabinClass.business => (1, 3),
    CabinClass.premium => (4, 6),
    CabinClass.economy => (7, 22),
  };

  /// Business leaves the middle seats out.
  static bool exists(int row, String column) =>
      row > 3 || (column != 'B' && column != 'E');

  static int rowOf(String seat) =>
      int.parse(seat.substring(0, seat.length - 1));

  static bool isWindow(String seat) => seat.endsWith('A') || seat.endsWith('F');
  static bool isAisle(String seat) => seat.endsWith('C') || seat.endsWith('D');

  /// Dollars on top of the fare. Seats are free with Flex.
  static int surcharge(String seat, {FareFamily family = FareFamily.light}) {
    if (family.freeSeats) return 0;
    final row = rowOf(seat);
    if (exitRows.contains(row)) return 30;
    return row == 7 || row == 8 ? 18 : 0;
  }

  /// Seats sold to others, stable per flight and date.
  static bool isSold(String flightId, DateTime date, String seat) =>
      '$flightId${date.month}${date.day}$seat'.codeUnits.fold(
            7,
            (h, c) => (h * 31 + c) % 9973,
          ) %
          10 <
      4;

  /// Exit rows need an able adult in every seat.
  static bool allows(String seat, PassengerType type) =>
      type == PassengerType.adult || !exitRows.contains(rowOf(seat));

  /// Every seat of [cabin], front to back.
  static List<String> seatsOf(CabinClass cabin) {
    final (first, last) = rowsOf(cabin);
    return [
      for (var row = first; row <= last; row++)
        for (final column in columns)
          if (exists(row, column)) '$row$column',
    ];
  }

  /// Free-of-charge seats for a party: together in one row when possible, a
  /// lone traveller by [preference]. Empty when the cabin is too full.
  static List<String> suggest({
    required CabinClass cabin,
    required int count,
    required SeatPreference preference,
    required bool Function(String seat) isTaken,
  }) {
    final free = [
      for (final seat in seatsOf(cabin))
        if (!isTaken(seat) && surcharge(seat) == 0) seat,
    ];
    if (free.length < count) return const [];
    if (count == 1) {
      return [
        free.firstWhere(
          (s) => switch (preference) {
            SeatPreference.window => isWindow(s),
            SeatPreference.aisle => isAisle(s),
            SeatPreference.any => true,
          },
          orElse: () => free.first,
        ),
      ];
    }
    for (var i = 0; i + count <= free.length; i++) {
      final group = free.sublist(i, i + count);
      final start = columns.indexOf(group.first.characters.last);
      final isRow = group.indexed.every(
        (e) =>
            rowOf(e.$2) == rowOf(group.first) &&
            columns.indexOf(e.$2.characters.last) == start + e.$1,
      );
      if (isRow) return group;
    }
    return free.take(count).toList();
  }
}
