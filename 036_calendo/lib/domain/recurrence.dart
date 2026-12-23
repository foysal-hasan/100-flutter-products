import 'package:calendo/core/core.dart' show DateOnly, Equatable, Fmt;

enum Frequency {
  never('Does not repeat', ''),
  daily('Daily', 'day'),
  weekly('Weekly', 'week'),
  monthly('Monthly', 'month'),
  yearly('Yearly', 'year');

  const Frequency(this.label, this.unit);

  final String label;
  final String unit;
}

const weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// A repeat rule modelled on RFC 5545. Monthly and yearly rules skip periods
/// without the starting day, so "the 31st" does not drift to the 30th.
class Recurrence extends Equatable {
  const Recurrence({
    this.frequency = Frequency.never,
    this.interval = 1,
    this.weekdays = const {},
    this.until,
    this.count,
  }) : assert(interval > 0);

  static const never = Recurrence();

  final Frequency frequency;
  final int interval;

  /// ISO weekdays of a weekly rule. Empty means the weekday of the start.
  final Set<int> weekdays;

  /// Last day on which the event may start, inclusive.
  final DateTime? until;

  /// Total number of occurrences, including skipped ones.
  final int? count;

  bool get repeats => frequency != Frequency.never;
  bool get isFinite => !repeats || until != null || count != null;

  /// Ends the rule on [day], replacing any count.
  Recurrence endingOn(DateTime day) => Recurrence(
    frequency: frequency,
    interval: interval,
    weekdays: weekdays,
    until: day.dateOnly,
  );

  Recurrence withCount(int count) => Recurrence(
    frequency: frequency,
    interval: interval,
    weekdays: weekdays,
    count: count,
  );

  Recurrence onWeekdays(Set<int> days) => Recurrence(
    frequency: frequency,
    interval: interval,
    weekdays: days,
    until: until,
    count: count,
  );

  /// Lazily yields start times. Endless when the rule has no end, so callers
  /// must bound the iteration.
  Iterable<DateTime> starts(DateTime first) sync* {
    var produced = 0;
    for (final start in _candidates(first)) {
      if (until != null && start.dateOnly.isAfter(until!)) return;
      if (count != null && produced >= count!) return;
      produced++;
      yield start;
    }
  }

  Iterable<DateTime> _candidates(DateTime first) sync* {
    DateTime at(int year, int month, int day) =>
        DateTime(year, month, day, first.hour, first.minute);
    switch (frequency) {
      case Frequency.never:
        yield first;
      case Frequency.daily:
        for (var i = 0; ; i += interval) {
          yield at(first.year, first.month, first.day + i);
        }
      case Frequency.weekly:
        final days = (weekdays.isEmpty ? {first.weekday} : weekdays).toList()
          ..sort();
        final monday = first.day - first.weekday + 1;
        for (var week = 0; ; week += interval) {
          for (final day in days) {
            final start = at(
              first.year,
              first.month,
              monday + week * 7 + day - 1,
            );
            if (!start.isBefore(first)) yield start;
          }
        }
      case Frequency.monthly || Frequency.yearly:
        final step = frequency == Frequency.yearly ? 12 * interval : interval;
        for (var i = 0; ; i += step) {
          final start = at(first.year, first.month + i, first.day);
          if (start.day == first.day) yield start;
        }
    }
  }

  /// For example `Every 2 weeks on Mon, Wed until 3 Mar 2027`.
  String describe(DateTime first) {
    if (!repeats) return frequency.label;
    final days = (weekdays.isEmpty ? {first.weekday} : weekdays).toList()
      ..sort();
    final every = interval == 1
        ? 'Every ${frequency.unit}'
        : 'Every $interval ${frequency.unit}s';
    final body = switch (frequency) {
      Frequency.weekly when interval == 1 && days.join() == '12345' =>
        'Every weekday',
      Frequency.weekly =>
        '$every on ${days.map((d) => weekdayNames[d - 1]).join(', ')}',
      Frequency.monthly => '$every on day ${first.day}',
      Frequency.yearly => '$every on ${Fmt.dayMonth(first)}',
      _ => every,
    };
    final end = until != null
        ? ' until ${Fmt.date(until!)}'
        : count != null
        ? ', $count times'
        : '';
    return '$body$end';
  }

  @override
  List<Object?> get props => [frequency, interval, weekdays, until, count];
}
