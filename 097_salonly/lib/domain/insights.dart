import 'package:salonly/core/core.dart';

import 'catalogue.dart';
import 'visit.dart';

/// Salon performance over whole days, ending yesterday or today.
class SalonInsights {
  SalonInsights(this._all, this.artists, this.now, {this.days = 28})
    : from = DateTime(now.year, now.month, now.day - days + 1);

  final List<Visit> _all;
  final List<Artist> artists;
  final DateTime now;
  final int days;
  final DateTime from;

  late final List<Visit> _period = _all
      .where((v) => !v.start.isBefore(from) && !v.start.isAfter(now))
      .toList();

  late final List<Visit> completed = _period
      .where((v) => v.status == VisitStatus.completed)
      .toList();

  int get revenue => _sum(completed);

  int get tips => completed.fold(0, (sum, v) => sum + v.tipCents);

  int get averageTicket =>
      completed.isEmpty ? 0 : (revenue / completed.length).round();

  /// Share of finished bookings where the guest never came.
  double get noShowRate {
    final missed = _period.where((v) => v.status == VisitStatus.noShow).length;
    final ended = missed + completed.length;
    return ended == 0 ? 0 : missed / ended;
  }

  /// `(first day, revenue)` for each seven-day block, oldest first.
  List<(DateTime, int)> get weekly => [
    for (var i = 0; i < days ~/ 7; i++)
      () {
        final start = DateTime(from.year, from.month, from.day + i * 7);
        final end = DateTime(start.year, start.month, start.day + 7);
        return (
          start,
          _sum(
            completed.where(
              (v) => !v.start.isBefore(start) && v.start.isBefore(end),
            ),
          ),
        );
      }(),
  ];

  int revenueOf(String artistId) =>
      _sum(completed.where((v) => v.artistId == artistId));

  /// Worked minutes over the minutes [artist] was on shift, without lunch.
  double utilisation(Artist artist) {
    var shifts = 0;
    for (var i = 0; i < days; i++) {
      if (artist.worksOn(DateTime(from.year, from.month, from.day + i))) {
        shifts++;
      }
    }
    final available = shifts * (artist.closes - artist.opens - 1) * 60;
    final worked = completed
        .where((v) => v.artistId == artist.id)
        .fold(0, (sum, v) => sum + v.minutes);
    return available == 0 ? 0 : worked / available;
  }

  /// Service names by revenue, best first.
  List<(String, int, int)> get topServices {
    final totals = <String, (int, int)>{};
    for (final v in completed) {
      final (count, cents) = totals[v.title] ?? (0, 0);
      totals[v.title] = (count + 1, cents + v.subtotal);
    }
    return [
      for (final MapEntry(:key, :value) in totals.entries)
        (key, value.$1, value.$2),
    ]..sort((a, b) => b.$3.compareTo(a.$3));
  }

  static int _sum(Iterable<Visit> visits) =>
      visits.fold(0, (sum, v) => sum + v.subtotal - v.rewardCents);
}

/// `$42` or `$42.50`.
String money(int cents) =>
    Fmt.money(cents / 100, decimals: cents % 100 == 0 ? 0 : 2);

/// `1 h 30 min`.
String duration(int minutes) => minutes < 60
    ? '$minutes min'
    : '${minutes ~/ 60} h${minutes % 60 == 0 ? '' : ' ${minutes % 60} min'}';
