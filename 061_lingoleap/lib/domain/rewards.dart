import 'package:lingoleap/core/core.dart';

import 'learner.dart';
import 'session.dart';
import 'word.dart';

enum QuestGoal {
  xp('Earn {n} XP', 25, 10),
  sessions('Finish {n} sessions', 2, 10),
  answers('Get {n} answers right', 20, 15),
  perfect('Finish {n} session without a mistake', 1, 15),
  practice('Practise words {n} time', 1, 10);

  const QuestGoal(this.template, this.target, this.gems);

  final String template;
  final int target;
  final int gems;

  String get title => template.replaceFirst('{n}', '$target');
}

class Quest extends Equatable {
  const Quest({required this.goal, required this.day, required this.progress});

  final QuestGoal goal;
  final DateTime day;
  final int progress;

  String get rewardId => 'quest:${Fmt.pattern('y-MM-dd', day)}:${goal.name}';
  bool get isComplete => progress >= goal.target;
  double get ratio => (progress / goal.target).clamp(0.0, 1.0);

  @override
  List<Object?> get props => [goal, day, progress];
}

/// Three quests per day, rotating by date.
List<Quest> questsFor(DateTime now, Learner learner, List<SessionRecord> log) {
  final today = log.where((r) => r.at.isSameDay(now)).toList();
  final offset = DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(2024)).inDays;
  int progress(QuestGoal goal) => switch (goal) {
    QuestGoal.xp => learner.xpOn(now),
    QuestGoal.sessions => today.length,
    QuestGoal.answers => today.fold(0, (sum, r) => sum + r.correct),
    QuestGoal.perfect => today.where((r) => r.isPerfect).length,
    QuestGoal.practice =>
      today.where((r) => r.kind == SessionKind.practice).length,
  };
  return [
    for (var i = 0; i < 3; i++)
      () {
        final goal = QuestGoal.values[(offset + i) % QuestGoal.values.length];
        return Quest(goal: goal, day: now.dateOnly, progress: progress(goal));
      }(),
  ];
}

enum Medal {
  streak('On fire', 'Longest streak in days', [3, 7, 14, 30]),
  scholar('Scholar', 'Lessons completed', [1, 5, 10, 20]),
  collector('Collector', 'Words learned', [10, 25, 50, 100]),
  sharp('Sharpshooter', 'Sessions without a mistake', [1, 5, 15, 40]),
  xp('Leaper', 'Total XP earned', [100, 500, 1500, 5000]),
  reader('Storyteller', 'Stories finished', [1, 2, 3, 5]);

  const Medal(this.title, this.description, this.tiers);

  final String title;
  final String description;
  final List<int> tiers;
}

/// Progress of one medal through its tiers.
class MedalProgress extends Equatable {
  const MedalProgress({required this.medal, required this.value});

  static const gemsPerTier = 20;

  final Medal medal;
  final int value;

  /// Number of tiers reached.
  int get level => medal.tiers.where((tier) => value >= tier).length;
  bool get isMaxed => level == medal.tiers.length;
  int get nextTier => isMaxed ? medal.tiers.last : medal.tiers[level];
  double get ratio => (value / nextTier).clamp(0.0, 1.0);

  String rewardId(int level) => 'medal:${medal.name}:$level';

  /// Reached tiers whose reward was not collected yet.
  List<int> unclaimed(Learner learner) => [
    for (var i = 1; i <= level; i++)
      if (!learner.claimed.contains(rewardId(i))) i,
  ];

  @override
  List<Object?> get props => [medal, value];
}

List<MedalProgress> medalProgress({
  required Learner learner,
  required List<SessionRecord> log,
  required List<WordMemory> memories,
}) => [
  for (final medal in Medal.values)
    MedalProgress(
      medal: medal,
      value: switch (medal) {
        Medal.streak => learner.longestStreak,
        Medal.scholar => learner.completed.length,
        Medal.collector => memories.where((m) => m.stage > 0).length,
        Medal.sharp => log.where((r) => r.isPerfect).length,
        Medal.xp => learner.totalXp,
        Medal.reader => learner.stories.length,
      },
    ),
];
