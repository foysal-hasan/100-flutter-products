/// Distance unit chosen by the runner. Domain data is always metric.
enum DistanceUnit {
  km('km', 1),
  mi('mi', 0.621371);

  const DistanceUnit(this.label, this.perKm);

  final String label;
  final double perKm;

  double fromKm(double km) => km * perKm;

  double toKm(double value) => value / perKm;

  /// `6.2 km`
  String distance(double km, {int decimals = 1}) =>
      '${fromKm(km).toStringAsFixed(decimals)} $label';

  /// `5:30 /km` for a pace given in seconds per kilometre.
  String pace(double secondsPerKm) => '${paceValue(secondsPerKm)} /$label';

  String paceValue(double secondsPerKm) => formatPace(secondsPerKm / perKm);
}

/// Seconds per kilometre, or zero before any distance is covered.
double averagePace(int seconds, double km) => km <= 0 ? 0 : seconds / km;

/// `5:30` for 330 seconds.
String formatPace(double seconds) {
  if (seconds <= 0 || !seconds.isFinite) return '--:--';
  final total = seconds.round();
  return '${total ~/ 60}:${(total % 60).toString().padLeft(2, '0')}';
}

/// Parses `28:30` or `1:42:05` into seconds; null when malformed.
int? parseDuration(String input) {
  final parts = input.trim().split(':');
  if (parts.length < 2 || parts.length > 3) return null;
  var total = 0;
  for (final (i, part) in parts.indexed) {
    final value = int.tryParse(part);
    if (value == null || value < 0 || (i > 0 && value > 59)) return null;
    total = total * 60 + value;
  }
  return total == 0 ? null : total;
}
