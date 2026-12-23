import 'package:pulsefit/core/core.dart';

import 'units.dart';

class UserPrefs extends Equatable {
  const UserPrefs({
    this.unit = WeightUnit.kg,
    this.weeklyGoal = 4,
    this.autoRest = true,
    this.restSeconds = 60,
    this.goalWeight = 78,
    this.inboxSeen,
  });

  final WeightUnit unit;

  /// Workouts per week.
  final int weeklyGoal;

  /// Starts the rest timer after every working set.
  final bool autoRest;

  /// Rest given to exercises added to a new program.
  final int restSeconds;

  /// Target body weight in kilograms.
  final double goalWeight;
  final DateTime? inboxSeen;

  /// Before the inbox is first opened, only the last week counts as new.
  DateTime unreadSince(DateTime now) =>
      inboxSeen ?? DateTime(now.year, now.month, now.day - 7);

  UserPrefs copyWith({
    WeightUnit? unit,
    int? weeklyGoal,
    bool? autoRest,
    int? restSeconds,
    double? goalWeight,
    DateTime? inboxSeen,
  }) => UserPrefs(
    unit: unit ?? this.unit,
    weeklyGoal: weeklyGoal ?? this.weeklyGoal,
    autoRest: autoRest ?? this.autoRest,
    restSeconds: restSeconds ?? this.restSeconds,
    goalWeight: goalWeight ?? this.goalWeight,
    inboxSeen: inboxSeen ?? this.inboxSeen,
  );

  @override
  List<Object?> get props => [
    unit,
    weeklyGoal,
    autoRest,
    restSeconds,
    goalWeight,
    inboxSeen,
  ];
}
