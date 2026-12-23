import 'package:lingoleap/core/core.dart';

import 'learner.dart';
import 'league.dart';
import 'rewards.dart';
import 'word.dart';

enum NoticeKind { streak, words, quest, medal, freeze, league, hearts }

/// An inbox entry derived from the learner's current data.
class Notice extends Equatable {
  const Notice({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.day,
  });

  /// Stable for the event, so reading it once keeps it read.
  final String id;
  final NoticeKind kind;
  final String title;
  final String body;
  final DateTime day;

  @override
  List<Object?> get props => [id, kind, title, body, day];
}

List<Notice> noticesFor({
  required DateTime now,
  required Learner learner,
  required List<WordMemory> memories,
  required List<Quest> quests,
  required List<MedalProgress> medals,
  required List<Standing> table,
}) {
  final today = now.dateOnly;
  final key = Fmt.pattern('y-MM-dd', today);
  final due = memories.where((m) => m.isDue(now)).length;
  final streak = learner.streakAt(now);
  final me = table.where((s) => s.isMe).firstOrNull;
  final frozen = learner.frozenDays.toList()..sort((a, b) => b.compareTo(a));
  return [
    if (streak > 0 && learner.xpOn(now) == 0)
      Notice(
        id: 'streak:$key',
        kind: NoticeKind.streak,
        title: 'Keep your $streak-day streak',
        body: 'One short session today is enough.',
        day: today,
      ),
    for (final quest in quests)
      if (quest.isComplete && !learner.claimed.contains(quest.rewardId))
        Notice(
          id: quest.rewardId,
          kind: NoticeKind.quest,
          title: 'Quest complete',
          body: '${quest.goal.title}: collect ${quest.goal.gems} gems.',
          day: today,
        ),
    for (final medal in medals)
      for (final level in medal.unclaimed(learner))
        Notice(
          id: medal.rewardId(level),
          kind: NoticeKind.medal,
          title: '${medal.medal.title}, level $level',
          body: 'Medal earned. Collect ${MedalProgress.gemsPerTier} gems.',
          day: today,
        ),
    if (due > 0)
      Notice(
        id: 'words:$key',
        kind: NoticeKind.words,
        title: '$due ${due == 1 ? 'word is' : 'words are'} ready to review',
        body: 'Reviewing now fixes them in long-term memory.',
        day: today,
      ),
    if (me != null)
      Notice(
        id: 'league:$key:${me.rank <= promotionPlaces}',
        kind: NoticeKind.league,
        title: me.rank <= promotionPlaces
            ? 'You are in the promotion zone'
            : 'You are number ${me.rank} this week',
        body: me.rank <= promotionPlaces
            ? 'Hold a top $promotionPlaces place until Sunday night.'
            : 'The top $promotionPlaces move up on Monday.',
        day: today,
      ),
    if (learner.heartsAt(now) <= 1)
      Notice(
        id: 'hearts:$key',
        kind: NoticeKind.hearts,
        title: 'Hearts are running low',
        body: 'Practise words to win one back.',
        day: today,
      ),
    for (final day in frozen.take(3))
      Notice(
        id: 'freeze:${Fmt.pattern('y-MM-dd', day)}',
        kind: NoticeKind.freeze,
        title: 'A streak freeze saved you',
        body: 'You missed ${Fmt.weekday(day)}, but the streak lives on.',
        day: day,
      ),
  ];
}
