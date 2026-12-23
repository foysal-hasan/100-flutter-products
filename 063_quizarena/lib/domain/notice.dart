import 'package:quizarena/core/core.dart';

import 'career.dart';
import 'duel.dart';
import 'player.dart';

enum NoticeKind { turn, result, daily, medal, expiring }

class Notice extends Equatable {
  const Notice({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    this.targetId = '',
  });

  final String id;
  final NoticeKind kind;
  final String title;
  final String body;

  /// Duel to open.
  final String targetId;

  @override
  List<Object?> get props => [id, kind, title, body, targetId];
}

List<Notice> noticesFor({
  required DateTime now,
  required Career career,
  required Player player,
  required List<Duel> duels,
  required List<Rival> rivals,
  required List<MedalProgress> medals,
}) {
  final names = {for (final r in rivals) r.id: r.name};
  final streak = career.dailyStreak(now);
  final recent = duels.where((d) => now.difference(d.createdAt).inDays < 7);
  return [
    if (career.dailyOn(now) == null)
      Notice(
        id: 'daily:${Fmt.pattern('y-MM-dd', now)}',
        kind: NoticeKind.daily,
        title: 'Today\'s challenge is open',
        body: streak == 0
            ? 'Seven questions, one attempt.'
            : 'Keep your $streak-day streak going.',
      ),
    for (final duel in recent)
      if (names[duel.opponentId] case final name?)
        switch (duel.statusAt(now)) {
          DuelStatus.yourTurn
              when duel.expiresAt.difference(now).inHours < 12 =>
            Notice(
              id: 'expiring:${duel.id}',
              kind: NoticeKind.expiring,
              title: 'Duel with $name ends soon',
              body:
                  '${duel.expiresAt.difference(now).inHours} hours left to '
                  'play.',
              targetId: duel.id,
            ),
          DuelStatus.yourTurn => Notice(
            id: 'turn:${duel.id}',
            kind: NoticeKind.turn,
            title: duel.startedByMe
                ? 'Your duel with $name is waiting'
                : '$name challenged you',
            body: '${duel.category?.label ?? 'Mixed'}, five questions.',
            targetId: duel.id,
          ),
          DuelStatus.waiting => null,
          final result => Notice(
            id: 'result:${duel.id}',
            kind: NoticeKind.result,
            title: switch (result) {
              DuelStatus.won => 'You beat $name',
              DuelStatus.draw => 'A draw with $name',
              DuelStatus.expired => 'Duel with $name expired',
              _ => '$name won the duel',
            },
            body: '${duel.myTotal} to ${duel.theirTotal} points.',
            targetId: duel.id,
          ),
        },
    for (final medal in medals)
      if (medal.unclaimedLevel(player) case final level?)
        Notice(
          id: 'medal:${medal.rewardId(level)}',
          kind: NoticeKind.medal,
          title: '${medal.medal.title}, level $level',
          body: 'Collect ${MedalProgress.coinsPerTier} coins.',
        ),
  ].nonNulls.toList();
}
