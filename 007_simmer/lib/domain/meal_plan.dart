import 'package:simmer/core/core.dart' show DateOnly, Entity;

enum MealSlot {
  breakfast('Breakfast'),
  lunch('Lunch'),
  dinner('Dinner');

  const MealSlot(this.label);

  final String label;

  /// The meal people think about at [time].
  static MealSlot at(DateTime time) => switch (time.hour) {
    < 10 => breakfast,
    < 15 => lunch,
    _ => dinner,
  };
}

class PlannedMeal extends Entity {
  const PlannedMeal({
    required this.id,
    required this.date,
    required this.slot,
    required this.recipeId,
    required this.servings,
    this.cooked = false,
  });

  @override
  final String id;

  /// Midnight of the planned day.
  final DateTime date;
  final MealSlot slot;
  final String recipeId;
  final int servings;
  final bool cooked;

  PlannedMeal copyWith({
    String? id,
    DateTime? date,
    MealSlot? slot,
    int? servings,
    bool? cooked,
  }) => PlannedMeal(
    id: id ?? this.id,
    date: date ?? this.date,
    slot: slot ?? this.slot,
    recipeId: recipeId,
    servings: servings ?? this.servings,
    cooked: cooked ?? this.cooked,
  );

  @override
  List<Object?> get props => [id, date, slot, recipeId, servings, cooked];
}

/// Seven days starting on [firstWeekday] (1 is Monday) that contain [day].
/// Built from calendar fields, so daylight saving changes do not shift days.
List<DateTime> weekOf(DateTime day, {int firstWeekday = DateTime.monday}) {
  final back = (day.weekday - firstWeekday) % 7;
  return [
    for (var i = 0; i < 7; i++)
      DateTime(day.year, day.month, day.day - back + i),
  ];
}

List<PlannedMeal> mealsOn(List<PlannedMeal> meals, DateTime day) =>
    meals.where((m) => m.date.isSameDay(day)).toList()
      ..sort((a, b) => a.slot.index.compareTo(b.slot.index));

/// Copies of last week's meals for the week starting at [weekStart], leaving
/// out slots that are already planned.
List<PlannedMeal> repeatLastWeek(
  List<PlannedMeal> meals,
  DateTime weekStart,
  String Function() newId,
) {
  bool taken(DateTime date, MealSlot slot) =>
      meals.any((m) => m.slot == slot && m.date.isSameDay(date));
  return [
    for (var i = 0; i < 7; i++)
      for (final m in mealsOn(
        meals,
        DateTime(weekStart.year, weekStart.month, weekStart.day - 7 + i),
      ))
        if (!taken(
          DateTime(weekStart.year, weekStart.month, weekStart.day + i),
          m.slot,
        ))
          m.copyWith(
            id: newId(),
            date: DateTime(weekStart.year, weekStart.month, weekStart.day + i),
            cooked: false,
          ),
  ];
}
