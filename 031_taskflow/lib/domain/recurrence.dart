import 'package:taskflow/core/core.dart';

enum RecurrenceUnit {
  day('day', 'days'),
  weekday('weekday', 'weekdays'),
  week('week', 'weeks'),
  month('month', 'months');

  const RecurrenceUnit(this.singular, this.plural);

  final String singular;
  final String plural;
}

/// A repeat rule such as "every 2 weeks".
class Recurrence extends Equatable {
  const Recurrence(this.unit, {this.every = 1, this.anchorDay});

  final RecurrenceUnit unit;
  final int every;

  /// Preferred day of the month. Keeps a rule created on the 31st from drifting
  /// to the 28th after February.
  final int? anchorDay;

  String get label => every == 1
      ? 'Every ${unit.singular}'
      : 'Every $every ${every == 1 ? unit.singular : unit.plural}';

  /// The occurrence following [from], keeping its time of day.
  DateTime next(DateTime from) {
    DateTime plusDays(DateTime d, int days) =>
        DateTime(d.year, d.month, d.day + days, d.hour, d.minute);
    switch (unit) {
      case RecurrenceUnit.day:
        return plusDays(from, every);
      case RecurrenceUnit.week:
        return plusDays(from, every * 7);
      case RecurrenceUnit.weekday:
        var result = from;
        for (var left = every; left > 0;) {
          result = plusDays(result, 1);
          if (result.weekday <= DateTime.friday) left--;
        }
        return result;
      case RecurrenceUnit.month:
        final lastDay = DateTime(from.year, from.month + every + 1, 0).day;
        final wanted = anchorDay ?? from.day;
        return DateTime(
          from.year,
          from.month + every,
          wanted > lastDay ? lastDay : wanted,
          from.hour,
          from.minute,
        );
    }
  }

  /// The first occurrence after [from] that is later than the day of [now], so
  /// finishing a long-overdue task does not create another overdue one.
  DateTime nextAfter(DateTime from, DateTime now) {
    var result = next(from);
    while (!result.dateOnly.isAfter(now.dateOnly)) {
      result = next(result);
    }
    return result;
  }

  @override
  List<Object?> get props => [unit, every, anchorDay];
}
