import 'package:wordsmith/core/core.dart';

/// Persisted product preferences.
class ReaderSettings extends Equatable {
  const ReaderSettings({
    this.dailyGoal = 20,
    this.newPerDay = 5,
    this.showPhonetic = true,
    this.forgiveTypos = true,
  });

  /// Answers per day.
  final int dailyGoal;
  final int newPerDay;
  final bool showPhonetic;

  /// Accepts one wrong letter in spelling quizzes.
  final bool forgiveTypos;

  ReaderSettings copyWith({
    int? dailyGoal,
    int? newPerDay,
    bool? showPhonetic,
    bool? forgiveTypos,
  }) => ReaderSettings(
    dailyGoal: dailyGoal ?? this.dailyGoal,
    newPerDay: newPerDay ?? this.newPerDay,
    showPhonetic: showPhonetic ?? this.showPhonetic,
    forgiveTypos: forgiveTypos ?? this.forgiveTypos,
  );

  @override
  List<Object?> get props => [dailyGoal, newPerDay, showPhonetic, forgiveTypos];
}
