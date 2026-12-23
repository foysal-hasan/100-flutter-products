import 'cinema.dart';
import 'ticket.dart';

enum SeatPreference {
  front('Front'),
  middle('Middle'),
  back('Back');

  const SeatPreference(this.label);

  final String label;
}

/// Seats of one screening. A seat is a row letter and a number, such as `D7`.
class SeatMap {
  SeatMap(this.screening, Iterable<Ticket> tickets)
    : taken = {
        ..._sold(screening),
        for (final ticket in tickets)
          if (ticket.screeningId == screening.id && !ticket.isCancelled)
            ...ticket.seats,
      };

  static const maxSeats = 8;

  final Screening screening;
  final Set<String> taken;

  int get columns => screening.format.columns;

  List<String> get rows => [
    for (var r = 0; r < screening.format.rows; r++) String.fromCharCode(65 + r),
  ];

  int get free => rows.length * columns - taken.length;

  /// Last two rows carry a premium.
  bool isPremium(String seat) => rows.indexOf(seat[0]) >= rows.length - 2;

  /// Wheelchair spaces sit at the ends of the front row.
  bool isAccessible(String seat) => seat == 'A1' || seat == 'A$columns';

  /// Seats sold through other channels, stable for a screening.
  static Set<String> _sold(Screening screening) {
    final base = screening.id.codeUnits.fold(11, (a, b) => (a * 31 + b) % 9973);
    final busy = 1 + base % 4;
    return {
      for (var r = 0; r < screening.format.rows; r++)
        for (var c = 1; c <= screening.format.columns; c++)
          if ((base + r * 13 + (c ~/ 2) * 29 + r * (c ~/ 2) * 5) % 11 < busy)
            '${String.fromCharCode(65 + r)}$c',
    };
  }

  /// The free seat left stranded between occupied neighbours or a wall by
  /// [selection], or null. Seats that were already isolated do not count.
  String? strandedBy(Set<String> selection) {
    bool isBlocked(String row, int c, Set<String> occupied) =>
        c < 1 || c > columns || occupied.contains('$row$c');
    final after = {...taken, ...selection};
    for (final row in {for (final seat in selection) seat[0]}) {
      for (var c = 1; c <= columns; c++) {
        final seat = '$row$c';
        if (after.contains(seat)) continue;
        final isStranded =
            isBlocked(row, c - 1, after) && isBlocked(row, c + 1, after);
        final wasStranded =
            isBlocked(row, c - 1, taken) && isBlocked(row, c + 1, taken);
        if (isStranded && !wasStranded) return seat;
      }
    }
    return null;
  }

  /// [count] adjacent free seats nearest the centre of the preferred zone, or
  /// an empty set when no row can hold the group.
  Set<String> best(int count, SeatPreference preference) {
    final target = switch (preference) {
      SeatPreference.front => 1.0,
      SeatPreference.middle => rows.length / 2,
      SeatPreference.back => rows.length - 1.0,
    };
    Set<String> best = const {};
    var bestScore = double.infinity;
    for (final (r, row) in rows.indexed) {
      for (var start = 1; start + count - 1 <= columns; start++) {
        final seats = {for (var i = 0; i < count; i++) '$row${start + i}'};
        if (seats.any((s) => taken.contains(s) || isAccessible(s))) continue;
        final centre = start + (count - 1) / 2;
        final score =
            (r - target).abs() * 1.6 +
            (centre - (columns + 1) / 2).abs() +
            (strandedBy(seats) == null ? 0 : 1.5);
        if (score < bestScore) {
          bestScore = score;
          best = seats;
        }
      }
    }
    return best;
  }
}

/// `D4, D5, E1` in row then number order.
List<String> sortSeats(Iterable<String> seats) => seats.toList()
  ..sort((a, b) {
    final byRow = a[0].compareTo(b[0]);
    return byRow != 0
        ? byRow
        : int.parse(a.substring(1)).compareTo(int.parse(b.substring(1)));
  });
