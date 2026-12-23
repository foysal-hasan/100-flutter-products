import 'dart:math' as math;

import 'package:nutrilog/core/core.dart';

import 'nutrition.dart';

enum Sex { female, male }

enum ActivityLevel {
  sitting('Mostly sitting', 1.2),
  light('Lightly active', 1.375),
  moderate('Active most days', 1.55),
  high('Very active', 1.725);

  const ActivityLevel(this.label, this.factor);

  final String label;
  final double factor;
}

enum Pace {
  loseFast('Lose 0.5 kg a week', -550),
  lose('Lose 0.25 kg a week', -275),
  keep('Keep my weight', 0),
  gain('Gain 0.25 kg a week', 275);

  const Pace(this.label, this.delta);

  final String label;

  /// Daily calories relative to maintenance.
  final int delta;
}

class BodyProfile extends Equatable {
  const BodyProfile({
    this.sex = Sex.female,
    this.age = 32,
    this.heightCm = 170,
    this.weightKg = 68,
    this.activity = ActivityLevel.light,
    this.pace = Pace.lose,
  });

  final Sex sex;
  final int age;
  final int heightCm;
  final double weightKg;
  final ActivityLevel activity;
  final Pace pace;

  /// Mifflin-St Jeor resting energy in kcal.
  double get resting =>
      10 * weightKg + 6.25 * heightCm - 5 * age + (sex == Sex.male ? 5 : -161);

  int get maintenance => (resting * activity.factor).round();

  /// Commonly used lower limit without medical supervision.
  int get floor => sex == Sex.male ? 1500 : 1200;

  int get calories => math.max(floor, maintenance + pace.delta);

  /// True when the chosen pace was limited by [floor].
  bool get limited => maintenance + pace.delta < floor;

  /// 1.6 g protein per kilogram, 28% of energy from fat, the rest from carbs.
  Macros get targets {
    final protein = (weightKg * 1.6).roundToDouble();
    final fat = (calories * 0.28 / 9).roundToDouble();
    final carbs = math.max(
      50.0,
      ((calories - protein * 4 - fat * 9) / 4).roundToDouble(),
    );
    return Macros(protein: protein, carbs: carbs, fat: fat);
  }

  BodyProfile copyWith({
    Sex? sex,
    int? age,
    int? heightCm,
    double? weightKg,
    ActivityLevel? activity,
    Pace? pace,
  }) => BodyProfile(
    sex: sex ?? this.sex,
    age: age ?? this.age,
    heightCm: heightCm ?? this.heightCm,
    weightKg: weightKg ?? this.weightKg,
    activity: activity ?? this.activity,
    pace: pace ?? this.pace,
  );

  @override
  List<Object?> get props => [sex, age, heightCm, weightKg, activity, pace];
}

/// Movement that earns calories.
class Workout extends Entity {
  const Workout({
    required this.id,
    required this.name,
    required this.minutes,
    required this.calories,
    required this.date,
  });

  /// Activity names with their metabolic equivalents.
  static const kinds = {
    'Walking': 3.5,
    'Cycling': 6.8,
    'Running': 9.8,
    'Swimming': 6.0,
    'Strength training': 5.0,
    'Yoga': 2.8,
    'Dancing': 5.5,
  };

  static int estimate(String kind, int minutes, double weightKg) =>
      ((kinds[kind] ?? 4) * 3.5 * weightKg / 200 * minutes).round();

  @override
  final String id;
  final String name;
  final int minutes;
  final int calories;
  final DateTime date;

  @override
  List<Object?> get props => [id, name, minutes, calories, date];
}

class WeighIn extends Entity {
  const WeighIn({required this.date, required this.kg});

  final DateTime date;
  final double kg;

  /// One per day; a second replaces the first.
  @override
  String get id => dayKey(date);

  @override
  List<Object?> get props => [date, kg];
}

/// Smoothed weight, oldest first, which hides day-to-day water changes.
List<double> smoothWeights(List<WeighIn> weighIns) {
  final sorted = [...weighIns]..sort((a, b) => a.date.compareTo(b.date));
  final result = <double>[];
  for (final w in sorted) {
    result.add(result.isEmpty ? w.kg : result.last * 0.7 + w.kg * 0.3);
  }
  return result;
}
