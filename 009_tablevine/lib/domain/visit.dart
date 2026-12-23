import 'package:tablevine/core/core.dart' show Entity;

import 'booking.dart';
import 'venue.dart';

/// Diary entry written after a meal.
class Visit extends Entity {
  const Visit({
    required this.id,
    required this.bookingId,
    required this.venueId,
    required this.at,
    required this.party,
    required this.stars,
    required this.spent,
    required this.bestDish,
    required this.note,
  });

  @override
  final String id;
  final String bookingId;
  final String venueId;
  final DateTime at;
  final int party;
  final int stars;

  /// Whole bill in cents, zero when unknown.
  final int spent;
  final String bestDish;
  final String note;

  int get perPerson => party == 0 ? 0 : (spent / party).round();

  @override
  List<Object?> get props => [
    id,
    bookingId,
    venueId,
    at,
    party,
    stars,
    spent,
    bestDish,
    note,
  ];
}

/// Past bookings that have no diary entry yet, newest first.
List<Booking> unwrittenVisits(
  Iterable<Booking> bookings,
  Iterable<Visit> visits,
  DateTime now, {
  Duration within = const Duration(days: 30),
}) {
  final written = {for (final v in visits) v.bookingId};
  return bookings
      .where(
        (b) =>
            b.isPast(now) &&
            !written.contains(b.id) &&
            now.difference(b.endsAt) <= within,
      )
      .toList()
    ..sort((a, b) => b.at.compareTo(a.at));
}

class DiningStats {
  const DiningStats({
    required this.visits,
    required this.spent,
    required this.perPerson,
    required this.averageStars,
    required this.months,
    required this.byCuisine,
  });

  factory DiningStats.from(
    Iterable<Visit> visits,
    Iterable<Venue> venues,
    DateTime now, {
    int monthCount = 6,
  }) {
    final cuisines = {for (final v in venues) v.id: v.cuisine};
    final first = DateTime(now.year, now.month - monthCount + 1);
    final recent = visits.where((v) => !v.at.isBefore(first)).toList();
    final priced = recent.where((v) => v.spent > 0);
    final guests = priced.fold(0, (sum, v) => sum + v.party);
    final spent = priced.fold(0, (sum, v) => sum + v.spent);
    final counts = <String, int>{};
    for (final v in recent) {
      final cuisine = cuisines[v.venueId] ?? 'Other';
      counts.update(cuisine, (n) => n + 1, ifAbsent: () => 1);
    }
    return DiningStats(
      visits: recent.length,
      spent: spent,
      perPerson: guests == 0 ? 0 : (spent / guests).round(),
      averageStars: recent.isEmpty
          ? 0
          : recent.fold(0, (sum, v) => sum + v.stars) / recent.length,
      months: [
        for (var i = 0; i < monthCount; i++)
          () {
            final month = DateTime(first.year, first.month + i);
            return (
              month,
              recent
                  .where(
                    (v) => v.at.year == month.year && v.at.month == month.month,
                  )
                  .length,
            );
          }(),
      ],
      byCuisine: counts.entries.map((e) => (e.key, e.value)).toList()
        ..sort((a, b) => b.$2.compareTo(a.$2)),
    );
  }

  final int visits;
  final int spent;
  final int perPerson;
  final double averageStars;
  final List<(DateTime, int)> months;
  final List<(String, int)> byCuisine;
}
