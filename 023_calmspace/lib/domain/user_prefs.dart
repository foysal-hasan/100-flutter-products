import 'package:calmspace/core/core.dart';

class UserPrefs extends Equatable {
  const UserPrefs({
    this.goalMinutes = 10,
    this.preferredMinutes = 8,
    this.grace = true,
    this.haptics = true,
    this.showCountdown = true,
    this.lettersSeen,
  });

  final int goalMinutes;

  /// Usual session length, used for suggestions.
  final int preferredMinutes;

  /// Forgives one missed day a week in the streak.
  final bool grace;
  final bool haptics;

  /// Shows remaining time while practising.
  final bool showCountdown;
  final DateTime? lettersSeen;

  UserPrefs copyWith({
    int? goalMinutes,
    int? preferredMinutes,
    bool? grace,
    bool? haptics,
    bool? showCountdown,
    DateTime? lettersSeen,
  }) => UserPrefs(
    goalMinutes: goalMinutes ?? this.goalMinutes,
    preferredMinutes: preferredMinutes ?? this.preferredMinutes,
    grace: grace ?? this.grace,
    haptics: haptics ?? this.haptics,
    showCountdown: showCountdown ?? this.showCountdown,
    lettersSeen: lettersSeen ?? this.lettersSeen,
  );

  @override
  List<Object?> get props => [
    goalMinutes,
    preferredMinutes,
    grace,
    haptics,
    showCountdown,
    lettersSeen,
  ];
}
