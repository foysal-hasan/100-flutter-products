import 'package:radiogarden/core/core.dart';

class City extends Entity {
  const City({
    required this.id,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.utcOffsetMinutes,
  });

  /// The city name.
  @override
  final String id;
  final String country;
  final double latitude;
  final double longitude;
  final int utcOffsetMinutes;

  /// Wall-clock time in the city, as a UTC-flagged value.
  DateTime localTime(DateTime now) =>
      now.toUtc().add(Duration(minutes: utcOffsetMinutes));

  bool isNight(DateTime now) {
    final hour = localTime(now).hour;
    return hour < 6 || hour >= 20;
  }

  @override
  List<Object?> get props => [id, country, latitude, longitude];
}

class Station extends Entity {
  const Station({
    required this.id,
    required this.name,
    required this.city,
    required this.genre,
    required this.frequency,
    required this.color,
    required this.tagline,
    this.streamUrl = '',
    this.presetSlot,
    this.isCustom = false,
  });

  @override
  final String id;
  final String name;
  final String city;
  final String genre;
  final double frequency;
  final int color;
  final String tagline;
  final String streamUrl;

  /// Position among the presets, from zero, or null when not a preset.
  final int? presetSlot;

  /// Added by the user, so it can be edited and deleted.
  final bool isCustom;

  bool get isPreset => presetSlot != null;

  String get megahertz => frequency.toStringAsFixed(1);

  Station withSlot(int? slot) => Station(
    id: id,
    name: name,
    city: city,
    genre: genre,
    frequency: frequency,
    color: color,
    tagline: tagline,
    streamUrl: streamUrl,
    presetSlot: slot,
    isCustom: isCustom,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    city,
    genre,
    frequency,
    color,
    tagline,
    streamUrl,
    presetSlot,
  ];
}

/// Preset buttons, ordered by slot.
abstract final class Presets {
  static const limit = 8;

  static List<Station> of(List<Station> stations) =>
      stations.where((s) => s.isPreset).toList()
        ..sort((a, b) => a.presetSlot!.compareTo(b.presetSlot!));

  /// Stations that change when [station] is added or removed. Empty when every
  /// slot is taken.
  static List<Station> toggle(List<Station> stations, Station station) {
    final current = of(stations);
    if (!station.isPreset) {
      return current.length >= limit
          ? const []
          : [station.withSlot(current.length)];
    }
    return [
      station.withSlot(null),
      ..._renumber(current.where((s) => s.id != station.id).toList()),
    ];
  }

  /// Stations that change when the preset at [from] moves to [to].
  static List<Station> move(List<Station> stations, int from, int to) {
    final order = of(stations);
    order.insert(to, order.removeAt(from));
    return _renumber(order);
  }

  static List<Station> _renumber(List<Station> order) => [
    for (final (slot, station) in order.indexed)
      if (station.presetSlot != slot) station.withSlot(slot),
  ];
}
