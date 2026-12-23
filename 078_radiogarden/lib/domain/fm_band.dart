import 'station.dart';

/// FM band limits and tuning rules.
abstract final class FmBand {
  static const min = 87.5;
  static const max = 108.0;

  /// Distance at which the receiver locks on to a station.
  static const lockRange = 0.25;

  /// Closest two stations may sit on the dial.
  static const spacing = 0.3;

  static double clamp(double f) => (f.clamp(min, max) * 10).round() / 10;

  /// Closest station within [lockRange], or null between stations.
  static Station? stationAt(double frequency, List<Station> stations) {
    Station? best;
    var distance = lockRange;
    for (final s in stations) {
      final d = (s.frequency - frequency).abs();
      if (d <= distance) {
        best = s;
        distance = d;
      }
    }
    return best;
  }

  /// Reception from 0 (static) to 1 (dead on a station).
  static double signal(double frequency, List<Station> stations) {
    var best = 0.0;
    for (final s in stations) {
      final strength = 1 - (s.frequency - frequency).abs() / 0.5;
      if (strength > best) best = strength;
    }
    return best;
  }

  /// Next station up or down the band, wrapping at the ends.
  static Station? seek(
    double frequency,
    List<Station> stations, {
    required bool up,
  }) {
    if (stations.isEmpty) return null;
    final sorted = [...stations]
      ..sort((a, b) => a.frequency.compareTo(b.frequency));
    return up
        ? sorted.firstWhere(
            (s) => s.frequency > frequency + 0.05,
            orElse: () => sorted.first,
          )
        : sorted.lastWhere(
            (s) => s.frequency < frequency - 0.05,
            orElse: () => sorted.last,
          );
  }

  /// Why [value] cannot be used for a new station, or null. [exceptId] is the
  /// station being edited.
  static String? problem(
    String? value,
    List<Station> stations, {
    String? exceptId,
  }) {
    final frequency = double.tryParse(value?.trim() ?? '');
    if (frequency == null) return 'Enter a frequency';
    if (frequency < min || frequency > max) {
      return 'FM runs from $min to $max';
    }
    for (final s in stations) {
      if (s.id != exceptId &&
          (s.frequency - frequency).abs() < spacing - 1e-6) {
        return 'Too close to ${s.name} at ${s.megahertz}';
      }
    }
    return null;
  }
}
