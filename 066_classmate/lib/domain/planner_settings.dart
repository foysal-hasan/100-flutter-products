import 'package:classmate/core/core.dart';

/// Persisted product preferences.
class PlannerSettings extends Equatable {
  const PlannerSettings({
    this.sundayFirst = false,
    this.minimumAttendance = 80,
    this.weeklyGoalHours = 10,
    this.focusMinutes = 25,
    this.remindDays = 3,
    this.targetGpa = 3.5,
  });

  final bool sundayFirst;

  /// Percentage below which a course is flagged.
  final int minimumAttendance;
  final int weeklyGoalHours;
  final int focusMinutes;

  /// Days ahead that deadlines appear in the inbox.
  final int remindDays;
  final double targetGpa;

  int get firstWeekday => sundayFirst ? 7 : 1;

  PlannerSettings copyWith({
    bool? sundayFirst,
    int? minimumAttendance,
    int? weeklyGoalHours,
    int? focusMinutes,
    int? remindDays,
    double? targetGpa,
  }) => PlannerSettings(
    sundayFirst: sundayFirst ?? this.sundayFirst,
    minimumAttendance: minimumAttendance ?? this.minimumAttendance,
    weeklyGoalHours: weeklyGoalHours ?? this.weeklyGoalHours,
    focusMinutes: focusMinutes ?? this.focusMinutes,
    remindDays: remindDays ?? this.remindDays,
    targetGpa: targetGpa ?? this.targetGpa,
  );

  @override
  List<Object?> get props => [
    sundayFirst,
    minimumAttendance,
    weeklyGoalHours,
    focusMinutes,
    remindDays,
    targetGpa,
  ];
}
