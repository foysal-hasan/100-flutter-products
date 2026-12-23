import 'package:nutrilog/core/core.dart';

import 'nutrition.dart';
import 'profile.dart';

/// Entries, workouts and targets, answered per day.
class Diary {
  Diary({
    required this.entries,
    required List<Targets> targets,
    this.workouts = const [],
    this.countExercise = true,
  }) : _targets = [...targets]..sort((a, b) => a.from.compareTo(b.from)) {
    for (final entry in entries) {
      (_byDay[entry.date.dateOnly] ??= []).add(entry);
    }
  }

  final List<FoodEntry> entries;
  final List<Workout> workouts;

  /// Adds burned calories to the day's budget.
  final bool countExercise;
  final List<Targets> _targets;
  final Map<DateTime, List<FoodEntry>> _byDay = {};

  List<FoodEntry> on(DateTime day) => _byDay[day.dateOnly] ?? const [];

  Macros eatenOn(DateTime day) => totalMacros(on(day));

  Macros targetOn(DateTime day) {
    if (_targets.isEmpty) return Targets.fallback.macros;
    var result = _targets.first;
    for (final t in _targets) {
      if (t.from.dateOnly.isAfter(day.dateOnly)) break;
      result = t;
    }
    return result.macros;
  }

  List<Workout> workoutsOn(DateTime day) => [
    for (final w in workouts)
      if (w.date.isSameDay(day)) w,
  ];

  int burnedOn(DateTime day) =>
      workoutsOn(day).fold(0, (sum, w) => sum + w.calories);

  int budgetOn(DateTime day) =>
      targetOn(day).calories + (countExercise ? burnedOn(day) : 0);

  int leftOn(DateTime day) => budgetOn(day) - eatenOn(day).calories;

  /// From 90% of the target up to 110% of the budget counts as on target, so
  /// eating back exercise is allowed but never required.
  bool onTarget(DateTime day) {
    final eaten = eatenOn(day).calories;
    return eaten >= targetOn(day).calories * 0.9 &&
        eaten <= budgetOn(day) * 1.1 &&
        eaten > 0;
  }

  /// Consecutive days with something logged; today may still be empty.
  int loggingStreak(DateTime today) {
    var count = 0;
    for (var i = on(today).isEmpty ? 1 : 0; ; i++) {
      if (on(addDays(today, -i)).isEmpty) return count;
      count++;
    }
  }

  /// Average nutrients over the logged days among the [count] before [today].
  Macros average(int count, DateTime today) {
    final days = [
      for (var i = 1; i <= count; i++)
        if (on(addDays(today, -i)).isNotEmpty) eatenOn(addDays(today, -i)),
    ];
    if (days.isEmpty) return const Macros();
    return days.fold(const Macros(), (a, b) => a + b) * (1 / days.length);
  }

  /// Names logged most often up to now, most frequent first.
  List<(String, int)> frequent(DateTime now, {int days = 30}) {
    final from = addDays(now, -days);
    final counts = <String, int>{};
    for (final e in entries) {
      if (e.date.isBefore(from) || e.date.isAfter(addDays(now, 1))) continue;
      counts[e.name] = (counts[e.name] ?? 0) + 1;
    }
    final list = [for (final e in counts.entries) (e.key, e.value)]
      ..sort((a, b) {
        final order = b.$2.compareTo(a.$2);
        return order == 0 ? a.$1.compareTo(b.$1) : order;
      });
    return list;
  }
}

enum NutrientRule { atLeast, atMost }

/// General adult guidance used as a reference line.
enum Nutrient {
  fiber('Fibre', 'g', 28, NutrientRule.atLeast),
  sugar('Sugar', 'g', 90, NutrientRule.atMost),
  sodium('Sodium', 'mg', 2300, NutrientRule.atMost);

  const Nutrient(this.label, this.unit, this.reference, this.rule);

  final String label;
  final String unit;
  final double reference;
  final NutrientRule rule;

  double of(Macros m) => switch (this) {
    Nutrient.fiber => m.fiber,
    Nutrient.sugar => m.sugar,
    Nutrient.sodium => m.sodium,
  };

  bool isGood(double value) =>
      rule == NutrientRule.atLeast ? value >= reference : value <= reference;
}

enum HighlightKind { streak, target, protein, fiber, weight, over }

class Highlight extends Equatable {
  const Highlight(this.kind, this.date, this.title, this.body);

  final HighlightKind kind;

  /// Day to open when tapped.
  final DateTime date;
  final String title;
  final String body;

  @override
  List<Object?> get props => [kind, date, title, body];
}

/// What stood out over the last two weeks, newest first.
List<Highlight> highlights(
  Diary diary,
  List<WeighIn> weighIns,
  DateTime now, {
  required String Function(num kcal) energy,
}) {
  final result = <Highlight>[];
  for (var i = 1; i <= 14; i++) {
    final day = addDays(now, -i);
    if (diary.on(day).isEmpty) continue;
    final eaten = diary.eatenOn(day);
    final target = diary.targetOn(day);
    final over = eaten.calories - diary.budgetOn(day);
    if (diary.onTarget(day) && eaten.protein >= target.protein) {
      result.add(
        Highlight(
          HighlightKind.target,
          day,
          'Calories and protein on target',
          '${energy(eaten.calories)} with ${eaten.protein.round()} g protein',
        ),
      );
    } else if (over > diary.budgetOn(day) * 0.15) {
      result.add(
        Highlight(
          HighlightKind.over,
          day,
          '${energy(over)} over budget',
          'One day changes little. See what added up.',
        ),
      );
    } else if (eaten.protein < target.protein * 0.7) {
      result.add(
        Highlight(
          HighlightKind.protein,
          day,
          'Light on protein',
          '${eaten.protein.round()} of ${target.protein.round()} g',
        ),
      );
    } else if (eaten.fiber >= Nutrient.fiber.reference) {
      result.add(
        Highlight(
          HighlightKind.fiber,
          day,
          'Plenty of fibre',
          '${eaten.fiber.round()} g from whole foods',
        ),
      );
    }
  }
  final streak = diary.loggingStreak(now);
  if (streak >= 7) {
    result.add(
      Highlight(
        HighlightKind.streak,
        now.dateOnly,
        '$streak days logged in a row',
        'A full record makes every insight sharper.',
      ),
    );
  }
  final trend = smoothWeights(weighIns);
  if (trend.length >= 4) {
    final change = trend.last - trend[trend.length - 4];
    final latest = weighIns
        .map((w) => w.date)
        .reduce((a, b) => a.isAfter(b) ? a : b);
    if (change.abs() >= 0.2) {
      result.add(
        Highlight(
          HighlightKind.weight,
          latest.dateOnly,
          'Weight trend ${change < 0 ? 'down' : 'up'} '
              '${change.abs().toStringAsFixed(1)} kg',
          'Smoothed over your last four weigh-ins',
        ),
      );
    }
  }
  return result..sort((a, b) => b.date.compareTo(a.date));
}

String diaryCsv(Diary diary) {
  String quote(String v) => '"${v.replaceAll('"', '""')}"';
  return [
    'date,meal,food,grams,kcal,protein_g,carbs_g,fat_g,fibre_g,sugar_g,sodium_mg',
    for (final e in [
      ...diary.entries,
    ]..sort((a, b) => b.date.compareTo(a.date)))
      [
        dayKey(e.date),
        e.meal.label,
        quote(e.name),
        e.grams,
        e.macros.calories,
        for (final v in [
          e.macros.protein,
          e.macros.carbs,
          e.macros.fat,
          e.macros.fiber,
          e.macros.sugar,
          e.macros.sodium,
        ])
          v.toStringAsFixed(1),
      ].join(','),
  ].join('\n');
}
