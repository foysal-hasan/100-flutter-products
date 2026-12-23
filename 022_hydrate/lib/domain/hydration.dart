import 'package:hydrate/core/core.dart';

/// Something to drink, with its share of volume that counts as hydration.
class Beverage extends Entity {
  const Beverage({
    required this.id,
    required this.name,
    required this.factor,
    required this.icon,
    required this.color,
    this.caffeine = 0,
    this.sugar = 0,
    this.custom = false,
    this.archived = false,
  });

  static const unknown = Beverage(
    id: '',
    name: 'Drink',
    factor: 1,
    icon: 'water',
    color: 0xFF7A8794,
  );

  @override
  final String id;
  final String name;

  /// From 0 to 1.
  final double factor;
  final String icon;
  final int color;

  /// Milligrams per 100 ml.
  final double caffeine;

  /// Grams per 100 ml.
  final double sugar;
  final bool custom;

  /// Hidden from pickers but kept so that history stays readable.
  final bool archived;

  int hydration(int ml) => (ml * factor).round();
  int caffeineIn(int ml) => (ml * caffeine / 100).round();
  int sugarIn(int ml) => (ml * sugar / 100).round();

  Beverage archive({bool value = true}) => Beverage(
    id: id,
    name: name,
    factor: factor,
    icon: icon,
    color: color,
    caffeine: caffeine,
    sugar: sugar,
    custom: custom,
    archived: value,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    factor,
    icon,
    color,
    caffeine,
    sugar,
    custom,
    archived,
  ];
}

class Drink extends Entity {
  const Drink({
    required this.id,
    required this.beverageId,
    required this.millilitres,
    required this.at,
  });

  @override
  final String id;
  final String beverageId;
  final int millilitres;
  final DateTime at;

  @override
  List<Object?> get props => [id, beverageId, millilitres, at];
}

/// A saved container for one-tap logging.
class Cup extends Entity {
  const Cup({
    required this.id,
    required this.name,
    required this.millilitres,
    required this.beverageId,
  });

  @override
  final String id;
  final String name;
  final int millilitres;
  final String beverageId;

  @override
  List<Object?> get props => [id, name, millilitres, beverageId];
}

String dayKey(DateTime day) => Fmt.pattern('yyyy-MM-dd', day);

/// A daily goal that applies from [from] until the next change, so that raising
/// the goal never rewrites past days.
class GoalChange extends Entity {
  const GoalChange({required this.from, required this.millilitres});

  final DateTime from;
  final int millilitres;

  @override
  String get id => dayKey(from);

  @override
  List<Object?> get props => [from, millilitres];
}

/// What makes one day thirstier than usual.
class DayBoost extends Entity {
  const DayBoost({
    required this.day,
    this.activeMinutes = 0,
    this.hot = false,
    this.unwell = false,
  });

  final DateTime day;
  final int activeMinutes;
  final bool hot;
  final bool unwell;

  @override
  String get id => dayKey(day);

  int get extra =>
      (activeMinutes / 30 * 350).round() + (hot ? 500 : 0) + (unwell ? 500 : 0);

  DayBoost copyWith({int? activeMinutes, bool? hot, bool? unwell}) => DayBoost(
    day: day,
    activeMinutes: activeMinutes ?? this.activeMinutes,
    hot: hot ?? this.hot,
    unwell: unwell ?? this.unwell,
  );

  @override
  List<Object?> get props => [day, activeMinutes, hot, unwell];
}

/// Common guideline of 35 ml per kilogram, plus 350 ml per half hour of exercise.
int suggestedGoal({required int weightKg, required int activeMinutes}) {
  final raw = weightKg * 35 + activeMinutes / 30 * 350;
  return ((raw / 50).round() * 50).clamp(1000, maxGoal);
}

const maxGoal = 5000;
