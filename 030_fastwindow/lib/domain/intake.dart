import 'package:fastwindow/core/core.dart';

import 'fast.dart';

/// Units for water. Data is always in millilitres.
enum WaterUnit {
  ml('ml', 1),
  oz('oz', 0.033814);

  const WaterUnit(this.label, this.perMl);

  final String label;
  final double perMl;

  String format(int ml) => '${Fmt.number((ml * perMl).round())} $label';
}

class Drink extends Entity {
  const Drink({required this.id, required this.at, required this.ml});

  @override
  final String id;
  final DateTime at;
  final int ml;

  @override
  List<Object?> get props => [id, at, ml];
}

enum MealKind {
  meal('Meal'),
  snack('Snack'),
  drink('Drink');

  const MealKind(this.label);

  final String label;
}

class Meal extends Entity {
  const Meal({
    required this.id,
    required this.at,
    required this.kind,
    required this.title,
    this.note = '',
  });

  @override
  final String id;
  final DateTime at;
  final MealKind kind;
  final String title;
  final String note;

  @override
  List<Object?> get props => [id, at, kind, title, note];
}

int waterOn(DateTime day, Iterable<Drink> drinks) =>
    drinks.where((d) => d.at.isSameDay(day)).fold(0, (sum, d) => sum + d.ml);

/// True when [meal] was eaten during one of [fasts].
bool isInsideFast(Meal meal, Iterable<Fast> fasts, DateTime now) => fasts.any(
  (f) => meal.at.isAfter(f.start) && meal.at.isBefore(f.end ?? now),
);

/// Parts of [day] covered by fasts, in minutes after midnight.
List<(int, int)> fastingSpans(
  DateTime day,
  Iterable<Fast> fasts,
  DateTime now,
) {
  final start = day.dateOnly;
  final end = DateTime(start.year, start.month, start.day + 1);
  return [
    for (final fast in fasts)
      if (fast.start.isBefore(end) && (fast.end ?? now).isAfter(start))
        (
          fast.start.isBefore(start)
              ? 0
              : fast.start.hour * 60 + fast.start.minute,
          (fast.end ?? now).isBefore(end)
              ? (fast.end ?? now).hour * 60 + (fast.end ?? now).minute
              : 1440,
        ),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
}
