import 'package:skycast/core/core.dart';

import 'weather.dart';

class Trip extends Entity {
  const Trip({
    required this.id,
    required this.name,
    required this.cityId,
    required this.start,
    required this.end,
    this.packed = const {},
    this.extras = const [],
  });

  @override
  final String id;
  final String name;
  final String cityId;
  final DateTime start;

  /// Last day, inclusive.
  final DateTime end;

  /// Names of items already in the bag.
  final Set<String> packed;

  /// Items the user added.
  final List<String> extras;

  int get nights => DateTime.utc(
    end.year,
    end.month,
    end.day,
  ).difference(DateTime.utc(start.year, start.month, start.day)).inDays;

  bool includes(DateTime date) =>
      !date.dateOnly.isBefore(start.dateOnly) &&
      !date.dateOnly.isAfter(end.dateOnly);

  bool isPast(DateTime today) => end.dateOnly.isBefore(today.dateOnly);

  int daysUntil(DateTime today) => DateTime.utc(
    start.year,
    start.month,
    start.day,
  ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;

  /// Forecast days that fall inside the trip.
  List<Day> covered(Forecast? forecast) =>
      forecast?.days.where((d) => includes(d.date)).toList() ?? const [];

  Trip copyWith({Set<String>? packed, List<String>? extras}) => Trip(
    id: id,
    name: name,
    cityId: cityId,
    start: start,
    end: end,
    packed: packed ?? this.packed,
    extras: extras ?? this.extras,
  );

  @override
  List<Object?> get props => [id, name, cityId, start, end, packed, extras];
}

String? tripError(String name, DateTime start, DateTime end) {
  if (name.trim().isEmpty) return 'Give the trip a name';
  if (end.dateOnly.isBefore(start.dateOnly)) {
    return 'The trip ends before it starts';
  }
  final length = end.dateOnly.difference(start.dateOnly).inDays;
  if (length > 60) return 'Trips can be up to 60 days';
  return null;
}

class PackingItem extends Equatable {
  const PackingItem(this.name, this.reason);

  final String name;
  final String reason;

  @override
  List<Object?> get props => [name, reason];
}

/// What the forecast says to bring.
List<PackingItem> packingList(List<Day> days) {
  if (days.isEmpty) return const [];
  bool any(bool Function(Day d) test) => days.any(test);
  final wetDays = days.where((d) => d.sky.isWet && d.sky != Sky.snow).length;
  return [
    if (wetDays > 0)
      PackingItem(
        'Rain jacket',
        wetDays == 1 ? 'Rain on one day' : 'Rain on $wetDays days',
      ),
    if (any((d) => d.sky == Sky.snow))
      const PackingItem('Waterproof boots', 'Snow in the forecast'),
    if (any((d) => d.low <= 3))
      const PackingItem('Hat and gloves', 'Near or below freezing'),
    if (any((d) => d.low <= 10))
      const PackingItem('Warm coat', 'Cold mornings and evenings'),
    if (any((d) => d.high >= 24))
      const PackingItem('Light clothes', 'Warm afternoons'),
    if (any((d) => d.high >= 28))
      const PackingItem('Water bottle', 'Hot in the afternoon'),
    if (any((d) => d.uv >= 6))
      const PackingItem('Sunscreen', 'High UV around midday'),
    if (any((d) => d.uv >= 3))
      const PackingItem('Sunglasses', 'Bright daytime sun'),
    if (any((d) => d.high - d.low >= 10))
      const PackingItem('Layers', 'Big swings between day and night'),
    if (any((d) => d.windKmh >= 40))
      const PackingItem('Windbreaker', 'Strong wind expected'),
  ];
}
