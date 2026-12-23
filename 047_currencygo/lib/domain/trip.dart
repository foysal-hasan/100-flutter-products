import 'package:currencygo/core/core.dart';

enum SpendCategory {
  food('Food', Icons.restaurant_rounded, Color(0xFFF59E0B)),
  transport('Transport', Icons.directions_transit_rounded, Color(0xFF3B82F6)),
  stay('Stay', Icons.hotel_rounded, Color(0xFF8B5CF6)),
  shopping('Shopping', Icons.shopping_bag_rounded, Color(0xFFEC4899)),
  fun('Fun', Icons.local_activity_rounded, Color(0xFF14B8A6)),
  other('Other', Icons.more_horiz_rounded, Color(0xFF64748B));

  const SpendCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

/// Option id that marks a purchase made with cash on hand.
const cashId = 'cash';

class Spend extends Entity {
  const Spend({
    required this.id,
    required this.tripId,
    required this.title,
    required this.amount,
    required this.code,
    required this.usd,
    required this.category,
    required this.date,
    required this.paidWith,
    this.note = '',
  });

  @override
  final String id;
  final String tripId;
  final String title;
  final double amount;
  final String code;

  /// Value including fees, locked in on the day it was logged.
  final double usd;
  final SpendCategory category;
  final DateTime date;

  /// A payment option id, or [cashId].
  final String paidWith;
  final String note;

  bool matches(String query) =>
      '$title $note'.toLowerCase().contains(query.trim().toLowerCase());

  @override
  List<Object?> get props => [
    id,
    tripId,
    title,
    amount,
    code,
    usd,
    category,
    date,
    paidWith,
    note,
  ];
}

/// Cash bought or withdrawn for a trip.
class CashTopUp extends Entity {
  const CashTopUp({
    required this.id,
    required this.tripId,
    required this.code,
    required this.amount,
    required this.usd,
    required this.source,
    required this.date,
  });

  @override
  final String id;
  final String tripId;
  final String code;
  final double amount;

  /// What it cost, fees included.
  final double usd;
  final String source;
  final DateTime date;

  @override
  List<Object?> get props => [id, tripId, code, amount, usd, source, date];
}

/// Cash of one currency within a trip.
class CashPocket {
  const CashPocket({
    required this.code,
    required this.received,
    required this.spent,
    required this.costUsd,
  });

  final String code;
  final double received;
  final double spent;
  final double costUsd;

  double get left => received - spent;

  /// Units received per US dollar after fees.
  double get effectiveRate => costUsd == 0 ? 0 : received / costUsd;

  static List<CashPocket> of(
    Iterable<CashTopUp> topUps,
    Iterable<Spend> spends,
  ) {
    final codes = {for (final t in topUps) t.code};
    return [
      for (final code in codes)
        CashPocket(
          code: code,
          received: topUps
              .where((t) => t.code == code)
              .fold(0, (sum, t) => sum + t.amount),
          costUsd: topUps
              .where((t) => t.code == code)
              .fold(0, (sum, t) => sum + t.usd),
          spent: spends
              .where((s) => s.code == code && s.paidWith == cashId)
              .fold(0, (sum, s) => sum + s.amount),
        ),
    ];
  }
}

enum TripStatus { upcoming, active, past }

class Trip extends Entity {
  const Trip({
    required this.id,
    required this.name,
    required this.code,
    required this.start,
    required this.end,
    required this.budgetUsd,
    this.travellers = 1,
  });

  @override
  final String id;
  final String name;

  /// Local currency.
  final String code;

  /// First and last day, both included.
  final DateTime start;
  final DateTime end;

  /// Zero means no budget.
  final double budgetUsd;
  final int travellers;

  int get days => end.dateOnly.difference(start.dateOnly).inHours ~/ 24 + 1;

  TripStatus status(DateTime now) => now.dateOnly.isBefore(start.dateOnly)
      ? TripStatus.upcoming
      : now.dateOnly.isAfter(end.dateOnly)
      ? TripStatus.past
      : TripStatus.active;

  /// Days left including today; the whole trip before it starts.
  int daysLeft(DateTime now) => switch (status(now)) {
    TripStatus.upcoming => days,
    TripStatus.past => 0,
    TripStatus.active =>
      (end.dateOnly.difference(now.dateOnly).inHours / 24).round() + 1,
  };

  @override
  List<Object?> get props => [
    id,
    name,
    code,
    start,
    end,
    budgetUsd,
    travellers,
  ];
}

/// Budget progress of a trip.
class TripReport {
  TripReport(this.trip, Iterable<Spend> all, this.now)
    : spends = all.where((s) => s.tripId == trip.id).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  final Trip trip;
  final List<Spend> spends;
  final DateTime now;

  double get spent => spends.fold(0, (sum, s) => sum + s.usd);
  double get left => trip.budgetUsd - spent;
  double get ratio => trip.budgetUsd <= 0 ? 0 : spent / trip.budgetUsd;

  double get spentToday => spends
      .where((s) => s.date.isSameDay(now))
      .fold(0, (sum, s) => sum + s.usd);

  /// What can still be spent today: the money left this morning split over the
  /// remaining days, minus today's spending. Never negative.
  double get safeToday {
    final days = trip.daysLeft(now);
    if (trip.budgetUsd <= 0 || days == 0) return 0;
    final safe = (left + spentToday) / days - spentToday;
    return safe < 0 ? 0 : safe;
  }

  Map<SpendCategory, double> get byCategory {
    final totals = <SpendCategory, double>{};
    for (final s in spends) {
      totals.update(s.category, (v) => v + s.usd, ifAbsent: () => s.usd);
    }
    return Map.fromEntries(
      totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );
  }

  /// Spend per day for the last [count] days up to today or the trip's end.
  List<(DateTime, double)> daily(int count) {
    final last = trip.status(now) == TripStatus.past ? trip.end : now;
    return [
      for (var i = count - 1; i >= 0; i--)
        () {
          final day = DateTime(last.year, last.month, last.day - i);
          return (
            day,
            spends
                .where((s) => s.date.isSameDay(day))
                .fold<double>(0, (sum, s) => sum + s.usd),
          );
        }(),
    ];
  }
}

String tripCsv(TripReport report, String Function(String id) methodName) {
  String cell(String v) =>
      v.contains(RegExp('[",\n]')) ? '"${v.replaceAll('"', '""')}"' : v;
  return [
    'Date,Title,Category,Amount,Currency,USD,Paid with,Note',
    for (final s in report.spends.reversed)
      [
        s.date.toIso8601String().substring(0, 10),
        cell(s.title),
        s.category.label,
        s.amount,
        s.code,
        s.usd.toStringAsFixed(2),
        cell(methodName(s.paidWith)),
        cell(s.note),
      ].join(','),
  ].join('\n');
}
