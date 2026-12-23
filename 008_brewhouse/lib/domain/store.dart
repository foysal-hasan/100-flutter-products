import 'package:brewhouse/core/core.dart' show Entity;

class Store extends Entity {
  const Store({
    required this.id,
    required this.name,
    required this.street,
    required this.about,
    required this.distanceKm,
    required this.weekdayHours,
    required this.weekendHours,
    required this.queue,
    required this.amenities,
    required this.color,
    required this.mapX,
    required this.mapY,
  });

  @override
  final String id;
  final String name;
  final String street;
  final String about;
  final double distanceKm;

  /// Opening and closing in minutes after midnight. Equal values mean closed.
  final (int, int) weekdayHours;
  final (int, int) weekendHours;

  /// Orders waiting right now.
  final int queue;
  final List<String> amenities;
  final int color;

  /// Position on the drawn map, 0 to 1.
  final double mapX;
  final double mapY;

  (int, int) hoursOn(DateTime day) =>
      day.weekday >= DateTime.saturday ? weekendHours : weekdayHours;

  DateTime _at(DateTime day, int minute) =>
      DateTime(day.year, day.month, day.day, minute ~/ 60, minute % 60);

  DateTime opensOn(DateTime day) => _at(day, hoursOn(day).$1);
  DateTime closesOn(DateTime day) => _at(day, hoursOn(day).$2);

  bool isOpenAt(DateTime time) =>
      !time.isBefore(opensOn(time)) && time.isBefore(closesOn(time));

  /// Next opening within a week, or null when the store never opens.
  DateTime? nextOpening(DateTime time) {
    for (var i = 0; i < 8; i++) {
      final day = DateTime(time.year, time.month, time.day + i);
      final opens = opensOn(day);
      if (opens != closesOn(day) && opens.isAfter(time)) return opens;
    }
    return null;
  }

  /// Minutes to make [cups] behind the current queue.
  int prepMinutes(int cups) => 3 + queue + (cups * 1.5).ceil();

  /// Pickup times every ten minutes until closing. The first is as soon as the
  /// drinks can be ready. When today is over, the next opening day is offered.
  List<DateTime> pickupTimes(DateTime now, int cups) {
    if (isOpenAt(now)) {
      final today = _timesFrom(now, cups);
      if (today.isNotEmpty) return today;
    }
    final opens = nextOpening(now);
    return opens == null ? const [] : _timesFrom(opens, cups);
  }

  List<DateTime> _timesFrom(DateTime start, int cups) {
    final closes = closesOn(start);
    var time = start.add(Duration(minutes: prepMinutes(cups)));
    if (time.isAfter(closes)) return const [];
    final times = [time];
    time = DateTime(
      time.year,
      time.month,
      time.day,
      time.hour,
      (time.minute ~/ 10 + 1) * 10,
    );
    while (!time.isAfter(closes)) {
      times.add(time);
      time = time.add(const Duration(minutes: 10));
    }
    return times;
  }

  @override
  List<Object?> get props => [
    id,
    name,
    street,
    about,
    distanceKm,
    weekdayHours,
    weekendHours,
    queue,
    amenities,
    color,
    mapX,
    mapY,
  ];
}
