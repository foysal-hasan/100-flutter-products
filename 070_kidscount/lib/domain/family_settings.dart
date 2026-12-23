import 'package:kidscount/core/core.dart';

/// Choices parents make. They live behind the gate.
class FamilySettings extends Equatable {
  const FamilySettings({
    this.dailyMinutes = 20,
    this.rounds = 5,
    this.showAnswerAfter = 2,
    this.isVibrating = true,
    this.isCalm = false,
    this.playerId,
    this.extraMinutes = 0,
    this.extraDay = '',
  });

  /// Play time a day for each child; zero means no limit.
  final int dailyMinutes;

  /// Tasks in one game.
  final int rounds;

  /// Wrong tries before the right answer is pointed out.
  final int showAnswerAfter;
  final bool isVibrating;

  /// Less movement on screen.
  final bool isCalm;

  /// Child playing now.
  final String? playerId;

  /// Minutes added by a parent on [extraDay], formatted `yyyy-MM-dd`.
  final int extraMinutes;
  final String extraDay;

  static String dayKey(DateTime day) => Fmt.pattern('yyyy-MM-dd', day);

  /// Seconds left today after [played]; null without a limit.
  int? secondsLeft(int played, DateTime now) {
    if (dailyMinutes == 0) return null;
    final extra = extraDay == dayKey(now) ? extraMinutes : 0;
    final left = (dailyMinutes + extra) * 60 - played;
    return left < 0 ? 0 : left;
  }

  /// Adds [minutes] to what is left today. Time played over the limit does not
  /// eat into them.
  FamilySettings withExtra(int minutes, int played, DateTime now) {
    final today = extraDay == dayKey(now) ? extraMinutes : 0;
    final over = (played / 60).ceil() - dailyMinutes - today;
    return copyWith(
      extraMinutes: today + minutes + (over > 0 ? over : 0),
      extraDay: dayKey(now),
    );
  }

  FamilySettings copyWith({
    int? dailyMinutes,
    int? rounds,
    int? showAnswerAfter,
    bool? isVibrating,
    bool? isCalm,
    String? playerId,
    int? extraMinutes,
    String? extraDay,
  }) => FamilySettings(
    dailyMinutes: dailyMinutes ?? this.dailyMinutes,
    rounds: rounds ?? this.rounds,
    showAnswerAfter: showAnswerAfter ?? this.showAnswerAfter,
    isVibrating: isVibrating ?? this.isVibrating,
    isCalm: isCalm ?? this.isCalm,
    playerId: playerId ?? this.playerId,
    extraMinutes: extraMinutes ?? this.extraMinutes,
    extraDay: extraDay ?? this.extraDay,
  );

  @override
  List<Object?> get props => [
    dailyMinutes,
    rounds,
    showAnswerAfter,
    isVibrating,
    isCalm,
    playerId,
    extraMinutes,
    extraDay,
  ];
}
