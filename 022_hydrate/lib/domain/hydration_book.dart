import 'package:hydrate/core/core.dart';

import 'hydration.dart';

DateTime daysBefore(DateTime day, int count) =>
    DateTime(day.year, day.month, day.day - count);

/// Everything logged, indexed by day.
class HydrationBook {
  HydrationBook({
    required this.drinks,
    required List<Beverage> beverages,
    required List<GoalChange> goals,
    List<DayBoost> boosts = const [],
  }) : _beverages = {for (final b in beverages) b.id: b},
       _goals = [...goals]..sort((a, b) => a.from.compareTo(b.from)),
       _boosts = {for (final b in boosts) b.day.dateOnly: b} {
    for (final drink in drinks) {
      (_byDay[drink.at.dateOnly] ??= []).add(drink);
    }
  }

  static const defaultGoal = 2200;

  final List<Drink> drinks;
  final Map<String, Beverage> _beverages;
  final List<GoalChange> _goals;
  final Map<DateTime, DayBoost> _boosts;
  final Map<DateTime, List<Drink>> _byDay = {};

  Beverage beverage(String id) => _beverages[id] ?? Beverage.unknown;

  Beverage of(Drink drink) => beverage(drink.beverageId);

  int hydration(Drink drink) => of(drink).hydration(drink.millilitres);

  /// Drinks of [day], latest first.
  List<Drink> on(DateTime day) =>
      [...?_byDay[day.dateOnly]]..sort((a, b) => b.at.compareTo(a.at));

  int totalOn(DateTime day) =>
      (_byDay[day.dateOnly] ?? const []).fold(0, (s, d) => s + hydration(d));

  int caffeineOn(DateTime day) => (_byDay[day.dateOnly] ?? const []).fold(
    0,
    (s, d) => s + of(d).caffeineIn(d.millilitres),
  );

  int sugarOn(DateTime day) => (_byDay[day.dateOnly] ?? const []).fold(
    0,
    (s, d) => s + of(d).sugarIn(d.millilitres),
  );

  DayBoost boostOn(DateTime day) =>
      _boosts[day.dateOnly] ?? DayBoost(day: day.dateOnly);

  /// Goal before any boost.
  int baseGoalOn(DateTime day) {
    if (_goals.isEmpty) return defaultGoal;
    var goal = _goals.first.millilitres;
    for (final change in _goals) {
      if (change.from.dateOnly.isAfter(day.dateOnly)) break;
      goal = change.millilitres;
    }
    return goal;
  }

  int goalOn(DateTime day) =>
      (baseGoalOn(day) + boostOn(day).extra).clamp(0, maxGoal);

  double progressOn(DateTime day) => totalOn(day) / goalOn(day);

  bool metOn(DateTime day) => totalOn(day) >= goalOn(day);

  /// The first day with anything logged, or null.
  DateTime? get firstDay => _byDay.isEmpty
      ? null
      : _byDay.keys.reduce((a, b) => a.isBefore(b) ? a : b);

  /// Consecutive days at goal. An unfinished today does not break it.
  int streak(DateTime today) {
    var count = 0;
    for (var i = metOn(today) ? 0 : 1; ; i++) {
      if (!metOn(daysBefore(today, i))) return count;
      count++;
    }
  }

  int bestStreak() {
    var best = 0;
    for (final day in _byDay.keys) {
      if (!metOn(day) || metOn(daysBefore(day, -1))) continue;
      final length = streak(day);
      if (length > best) best = length;
    }
    return best;
  }

  /// The last [count] days ending on [today], oldest first.
  List<(DateTime, int)> lastDays(int count, DateTime today) => [
    for (var i = count - 1; i >= 0; i--)
      (daysBefore(today, i), totalOn(daysBefore(today, i))),
  ];

  /// Average hydration of the [count] full days before [today].
  int average(int count, DateTime today) {
    final first = firstDay;
    if (first == null) return 0;
    final days = [
      for (var i = 1; i <= count; i++)
        if (!daysBefore(today, i).isBefore(first)) daysBefore(today, i),
    ];
    return days.isEmpty
        ? 0
        : days.fold<int>(0, (s, d) => s + totalOn(d)) ~/ days.length;
  }

  Iterable<Drink> since(DateTime from) =>
      drinks.where((d) => !d.at.isBefore(from));
}
