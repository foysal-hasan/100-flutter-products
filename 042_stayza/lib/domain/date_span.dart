import 'package:stayza/core/core.dart';

/// Nights from [from] up to, not including, [to].
class DateSpan extends Equatable {
  const DateSpan(this.from, this.to);

  final DateTime from;
  final DateTime to;

  /// Counted on the calendar, so daylight saving never adds or drops a night.
  int get nights => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  /// Spans may share a changeover day but not a night.
  bool overlaps(DateSpan other) =>
      from.isBefore(other.to) && to.isAfter(other.from);

  bool containsNight(DateTime date) =>
      !date.dateOnly.isBefore(from) && date.dateOnly.isBefore(to);

  DateSpan shifted(int days) => DateSpan(
    DateTime(from.year, from.month, from.day + days),
    DateTime(to.year, to.month, to.day + days),
  );

  @override
  List<Object?> get props => [from, to];
}
