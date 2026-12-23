import 'package:pulsefit/core/core.dart';

/// A weigh-in with optional body-fat percentage and waist.
class BodyEntry extends Entity {
  const BodyEntry({
    required this.id,
    required this.date,
    required this.weight,
    this.bodyFat,
    this.waist,
  });

  @override
  final String id;
  final DateTime date;

  /// Kilograms.
  final double weight;
  final double? bodyFat;

  /// Centimetres.
  final double? waist;

  double? get leanMass =>
      bodyFat == null ? null : weight * (1 - bodyFat! / 100);

  @override
  List<Object?> get props => [id, date, weight, bodyFat, waist];
}

/// Weight change per week over the last [days], or null with too little data.
double? weeklyWeightTrend(
  List<BodyEntry> entries,
  DateTime now, {
  int days = 28,
}) {
  final from = DateTime(now.year, now.month, now.day - days);
  final recent = entries.where((e) => !e.date.isBefore(from)).toList()
    ..sort((a, b) => a.date.compareTo(b.date));
  if (recent.length < 2) return null;
  final span = recent.last.date.difference(recent.first.date).inDays;
  if (span < 7) return null;
  return (recent.last.weight - recent.first.weight) / span * 7;
}

/// Whole weeks until [goal] at the current [trend]; null when moving away.
int? weeksToGoal(double current, double goal, double? trend) {
  if ((current - goal).abs() < 0.05) return 0;
  if (trend == null || trend.abs() < 0.02) return null;
  final weeks = (goal - current) / trend;
  return weeks <= 0 || weeks > 104 ? null : weeks.ceil();
}
