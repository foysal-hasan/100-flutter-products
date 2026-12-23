import 'package:equatable/equatable.dart';

/// One budget month. It starts on the day the user gets paid, so
/// `startDay: 25` runs from the 25th to the 24th.
class Period extends Equatable {
  const Period._(this.start, this.end);

  factory Period.containing(DateTime day, {int startDay = 1}) {
    assert(startDay >= 1 && startDay <= 28);
    final month = day.day >= startDay ? day.month : day.month - 1;
    return Period._(
      DateTime(day.year, month, startDay),
      DateTime(day.year, month + 1, startDay),
    );
  }

  /// First day, inclusive.
  final DateTime start;

  /// First day of the next period, exclusive.
  final DateTime end;

  bool contains(DateTime d) => !d.isBefore(start) && d.isBefore(end);

  Period shift(int months) => Period._(
    DateTime(start.year, start.month + months, start.day),
    DateTime(start.year, start.month + months + 1, start.day),
  );

  int get days => DateTime.utc(
    end.year,
    end.month,
    end.day,
  ).difference(DateTime.utc(start.year, start.month, start.day)).inDays;

  /// Days elapsed including today, from 0 (future) to [days] (past).
  int elapsedDays(DateTime now) {
    if (now.isBefore(start)) return 0;
    if (!now.isBefore(end)) return days;
    return DateTime.utc(
          now.year,
          now.month,
          now.day,
        ).difference(DateTime.utc(start.year, start.month, start.day)).inDays +
        1;
  }

  /// Days left including today.
  int remainingDays(DateTime now) => now.isBefore(start) || !now.isBefore(end)
      ? 0
      : days - elapsedDays(now) + 1;

  /// The [count] periods ending with this one, oldest first.
  List<Period> trailing(int count) => [
    for (var i = count - 1; i >= 0; i--) shift(-i),
  ];

  @override
  List<Object?> get props => [start, end];
}
