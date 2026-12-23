import 'package:radiogarden/core/core.dart';

/// Recurring show. Times are in the listener's time zone; a show may run past
/// midnight.
class Program extends Entity {
  const Program({
    required this.id,
    required this.stationId,
    required this.title,
    required this.host,
    required this.description,
    required this.days,
    required this.startMinute,
    required this.durationMinutes,
  });

  @override
  final String id;
  final String stationId;
  final String title;
  final String host;
  final String description;

  /// ISO weekdays, Monday is 1.
  final Set<int> days;

  /// Minutes after midnight.
  final int startMinute;
  final int durationMinutes;

  /// Start of the episode on air at [now], or null.
  DateTime? airingSince(DateTime now) {
    for (final back in [0, 1]) {
      final start = _startOn(DateTime(now.year, now.month, now.day - back));
      if (start != null && !start.isAfter(now) && _end(start).isAfter(now)) {
        return start;
      }
    }
    return null;
  }

  /// First episode starting after [now].
  DateTime nextStart(DateTime now) {
    for (var ahead = 0; ahead <= 7; ahead++) {
      final start = _startOn(DateTime(now.year, now.month, now.day + ahead));
      if (start != null && start.isAfter(now)) return start;
    }
    throw StateError('Program $id has no broadcast days');
  }

  /// Episode starting on the calendar day of [day], or null.
  DateTime? startOn(DateTime day) =>
      _startOn(DateTime(day.year, day.month, day.day));

  DateTime? _startOn(DateTime day) => days.contains(day.weekday)
      ? DateTime(day.year, day.month, day.day, 0, startMinute)
      : null;

  DateTime _end(DateTime start) =>
      start.add(Duration(minutes: durationMinutes));

  String get daysLabel => describeDays(days);

  String get timeLabel =>
      '${_clock(startMinute)} to ${_clock(startMinute + durationMinutes)}';

  static String _clock(int minute) =>
      '${'${minute ~/ 60 % 24}'.padLeft(2, '0')}:'
      '${'${minute % 60}'.padLeft(2, '0')}';

  @override
  List<Object?> get props => [id, stationId, title, days, startMinute];
}

/// `Weekdays`, `Weekends`, `Every day` or `Mon, Wed`.
String describeDays(Set<int> days) {
  const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final sorted = days.toList()..sort();
  return switch (sorted.join()) {
    '1234567' => 'Every day',
    '12345' => 'Weekdays',
    '67' => 'Weekends',
    _ => sorted.map((d) => names[d - 1]).join(', '),
  };
}

/// Marks a program the user wants to hear about; the id is the program's.
class Follow extends Entity {
  const Follow({required this.id});

  @override
  final String id;

  @override
  List<Object?> get props => [id];
}
