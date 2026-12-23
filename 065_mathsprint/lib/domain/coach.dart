import 'package:mathsprint/core/core.dart';

import 'daily.dart';
import 'facts.dart';
import 'player.dart';
import 'run.dart';
import 'skill.dart';

enum TipKind { start, daily, trouble, levelUp, neglected, goal }

/// The most useful next step, computed from the player's runs.
class CoachTip extends Equatable {
  const CoachTip({
    required this.kind,
    required this.title,
    required this.body,
    this.skill,
  });

  final TipKind kind;
  final String title;
  final String body;
  final Skill? skill;

  @override
  List<Object?> get props => [kind, title, body, skill];
}

CoachTip coachTip(Player player, List<Run> runs, DateTime now) {
  if (runs.isEmpty) {
    return const CoachTip(
      kind: TipKind.start,
      title: 'Run your first sprint',
      body: 'One minute of addition shows where you stand.',
      skill: Skill.addition,
    );
  }
  final streak = dailyStreak(runs, now);
  if (dailyRunOn(runs, now) == null && streak >= 2) {
    return CoachTip(
      kind: TipKind.daily,
      title: 'Day ${streak + 1} is waiting',
      body: 'Finish today\'s set to keep your streak of $streak days.',
    );
  }
  final weak = FactBook(runs).count(FactState.weak);
  if (weak >= 3) {
    return CoachTip(
      kind: TipKind.trouble,
      title: '$weak times-table facts need work',
      body: 'A short drill with only those facts helps most right now.',
    );
  }
  final latest = runs.reduce((a, b) => a.at.isAfter(b.at) ? a : b);
  final skill = latest.skill;
  if (skill != null &&
      latest.accuracy >= 0.9 &&
      latest.level == player.levelOf(skill) &&
      latest.level < maxLevel) {
    return CoachTip(
      kind: TipKind.levelUp,
      title: 'Level ${latest.level + 1} is close',
      body:
          'You are accurate. Stay under '
          '${targetSeconds(latest.level).toStringAsFixed(1)} s per answer to '
          'move up in ${skill.label.toLowerCase()}.',
      skill: skill,
    );
  }
  for (final skill in Skill.basics) {
    final last = runs.where((r) => r.skill == skill);
    if (last.every((r) => now.difference(r.at).inDays >= 7)) {
      return CoachTip(
        kind: TipKind.neglected,
        title: 'Time for some ${skill.label.toLowerCase()}',
        body: 'You have not trained it this week.',
        skill: skill,
      );
    }
  }
  final left = player.weeklyGoal - runsThisWeek(runs, now);
  return CoachTip(
    kind: TipKind.goal,
    title: left > 0
        ? '$left ${left == 1 ? 'run' : 'runs'} to your weekly goal'
        : 'Weekly goal reached',
    body: left > 0
        ? 'A sprint takes one minute.'
        : 'Everything from here is extra speed.',
  );
}

enum Award {
  runner('Runner', 'Finished runs', [5, 25, 100]),
  sharp('Sharp', 'Runs without a mistake', [1, 10, 30]),
  tables('Table master', 'Fast times-table facts', [15, 40, 66]),
  regular('Regular', 'Daily sets in a row', [3, 7, 30]),
  climber('Climber', 'Levels gained in all skills', [5, 15, 40]),
  streaker('On a roll', 'Right answers in a row', [15, 30, 60]);

  const Award(this.title, this.description, this.tiers);

  final String title;
  final String description;
  final List<int> tiers;
}

class AwardProgress extends Equatable {
  const AwardProgress({required this.award, required this.value});

  final Award award;
  final int value;

  int get level => award.tiers.where((t) => value >= t).length;
  bool get isMaxed => level == award.tiers.length;
  int get target => isMaxed ? award.tiers.last : award.tiers[level];
  double get ratio => (value / target).clamp(0.0, 1.0);

  @override
  List<Object?> get props => [award, value];
}

List<AwardProgress> awardsFor(Player player, List<Run> runs, DateTime now) => [
  for (final award in Award.values)
    AwardProgress(
      award: award,
      value: switch (award) {
        Award.runner => runs.length,
        Award.sharp => runs.where((r) => r.isPerfect).length,
        Award.tables => FactBook(runs).count(FactState.fast),
        Award.regular => dailyStreak(runs, now),
        Award.climber => Skill.values.fold(
          0,
          (sum, s) => sum + player.levelOf(s) - 1,
        ),
        Award.streaker => runs.fold(
          0,
          (best, r) => r.bestStreak > best ? r.bestStreak : best,
        ),
      },
    ),
];
