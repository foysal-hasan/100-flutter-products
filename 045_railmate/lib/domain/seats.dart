import 'fares.dart';
import 'ticket.dart';

enum SeatWish { window, aisle, table, quiet }

/// Coach layout: eight rows of two and two. Rows 4 and 5 share tables.
abstract final class SeatPlan {
  static const seatsPerCoach = 32;

  static List<String> coachesOf(CoachClass coach) =>
      coach == CoachClass.first ? const ['A'] : const ['B', 'C', 'D', 'Q'];

  static bool isQuiet(String coach) => coach == 'Q' || coach == 'A';
  static bool isWindow(int seat) => seat % 4 == 1 || seat % 4 == 0;
  static bool isTable(int seat) => seat >= 13 && seat <= 20;

  /// Seats held by other travellers, stable per train, day and coach.
  static bool isTaken(String trainId, DateTime date, String coach, int seat) =>
      '$trainId${date.month}/${date.day}$coach$seat'.codeUnits.fold(
            7,
            (h, c) => (h * 31 + c) % 9973,
          ) %
          10 <
      4;

  /// Free seats for [count] people, next to each other when possible, matching
  /// [wish] for a single traveller. Null when no coach has room.
  static SeatReservation? suggest({
    required CoachClass coach,
    required int count,
    required SeatWish wish,
    required bool Function(String coach, int seat) isTaken,
  }) {
    final coaches = [...coachesOf(coach)];
    if (wish == SeatWish.quiet) {
      coaches.sort((a, b) => (isQuiet(b) ? 1 : 0) - (isQuiet(a) ? 1 : 0));
    }
    SeatReservation? fallback;
    for (final letter in coaches) {
      final free = [
        for (var seat = 1; seat <= seatsPerCoach; seat++)
          if (!isTaken(letter, seat)) seat,
      ];
      if (free.length < count) continue;
      fallback ??= SeatReservation(letter, free.take(count).toList());
      if (count == 1) {
        final match = free.where(
          (s) => switch (wish) {
            SeatWish.window || SeatWish.quiet => isWindow(s),
            SeatWish.aisle => !isWindow(s),
            SeatWish.table => isTable(s),
          },
        );
        if (match.isNotEmpty) return SeatReservation(letter, [match.first]);
        continue;
      }
      for (var i = 0; i + count <= free.length; i++) {
        final group = free.sublist(i, i + count);
        final isTogether =
            group.last - group.first == count - 1 &&
            (count > 2 || (group.first - 1) ~/ 2 == (group.last - 1) ~/ 2);
        if (isTogether) return SeatReservation(letter, group);
      }
    }
    return fallback;
  }
}
