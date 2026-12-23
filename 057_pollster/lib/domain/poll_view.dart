import 'package:pollster/core/core.dart';

import 'ballot.dart';
import 'people.dart';
import 'poll.dart';
import 'tally.dart';

/// Read-only snapshot of Pollster as the signed-in user may see it.
class PollView {
  PollView({
    required this.meId,
    required this.polls,
    required this.comments,
    required this.members,
    this.bonds = const [],
    this.reports = const [],
  });

  final String meId;
  final List<Poll> polls;
  final List<PollComment> comments;
  final List<Member> members;
  final List<Bond> bonds;
  final List<Report> reports;

  late final _polls = {for (final p in polls) p.id: p};
  late final _members = {for (final m in members) m.id: m};
  late final _bonds = {for (final b in bonds) b.id: b};
  late final _reported = {for (final r in reports) r.targetId};

  Poll? poll(String id) => _polls[id];
  Member? member(String id) => _members[id];
  Bond? bond(String memberId, BondKind kind) =>
      _bonds['${kind.name}_$memberId'];

  bool isBlocked(String id) => bond(id, BondKind.block) != null;
  bool isMuted(String id) => bond(id, BondKind.mute) != null;
  bool isFollowing(String id) => bond(id, BondKind.follow) != null;
  bool isQuiet(String id) => isBlocked(id) || isMuted(id);
  bool isReported(String id) => _reported.contains(id);

  /// Polls fit for the spotlight, browsing and search.
  Iterable<Poll> get visiblePolls =>
      polls.where((p) => !isQuiet(p.authorId) && !isReported(p.id));

  Iterable<Poll> get myPolls => polls.where((p) => p.authorId == meId);

  List<PollComment> commentsOf(String pollId) => [
    for (final c in comments)
      if (c.pollId == pollId && !isBlocked(c.authorId) && !isReported(c.id)) c,
  ];
}

enum NewsKind {
  closed('Results are in', Icons.flag_rounded),
  guessRight('You called it', Icons.auto_awesome_rounded),
  endingSoon('Closing soon', Icons.timer_outlined),
  comment('commented on your poll', Icons.chat_bubble_rounded),
  followed('asked something new', Icons.campaign_rounded),
  milestone('Your poll is growing', Icons.trending_up_rounded);

  const NewsKind(this.label, this.icon);

  final String label;
  final IconData icon;
}

class NewsItem extends Equatable {
  const NewsItem({
    required this.id,
    required this.kind,
    required this.at,
    required this.pollId,
    required this.text,
    this.actorId,
  });

  final String id;
  final NewsKind kind;
  final DateTime at;
  final String pollId;
  final String text;
  final String? actorId;

  bool isUnread(Set<String> readIds, DateTime now) =>
      !readIds.contains(id) && now.difference(at) < const Duration(days: 3);

  /// Whether the tab badge counts this. New polls by followed members are
  /// listed but do not ask for attention.
  bool isPending(Set<String> readIds, DateTime now) =>
      kind != NewsKind.followed && isUnread(readIds, now);

  @override
  List<Object?> get props => [id, kind, at, pollId, text, actorId];
}

const _milestones = [1000, 500, 100, 10];

/// Everything worth telling the user, newest first.
List<NewsItem> buildNews(PollView view, DateTime now) {
  final items = <NewsItem>[];
  void add(
    NewsKind kind,
    Poll poll,
    DateTime at,
    String text, {
    String? actor,
    String? key,
  }) => items.add(
    NewsItem(
      id: '${kind.name}_${key ?? poll.id}',
      kind: kind,
      at: at,
      pollId: poll.id,
      text: text,
      actorId: actor,
    ),
  );

  for (final p in view.polls) {
    if (view.isQuiet(p.authorId) || view.isReported(p.id)) continue;
    final isMine = p.authorId == view.meId;
    final involved = isMine || p.hasVoted || p.saved;
    if (!p.isOpen(now) && involved) {
      final leader = p.leader;
      final winner = leader == null ? 'It is a tie' : p.options[leader].label;
      if (guessResult(p, now) == GuessResult.right) {
        add(
          NewsKind.guessRight,
          p,
          p.endsAt,
          '$winner won "${p.question}" +${guessPoints(p, now)} points',
        );
      } else {
        add(NewsKind.closed, p, p.endsAt, '$winner: ${p.question}');
      }
    }
    final left = p.endsAt.difference(now);
    if (p.isOpen(now) && p.saved && !p.hasVoted && left.inHours < 24) {
      add(
        NewsKind.endingSoon,
        p,
        p.endsAt.subtract(const Duration(hours: 24)),
        '${timeLeft(p.endsAt, now)} to vote: ${p.question}',
      );
    }
    if (isMine) {
      final reached = _milestones.where((m) => p.otherVoters >= m).firstOrNull;
      if (reached != null) {
        final end = p.isOpen(now) ? now : p.endsAt;
        add(
          NewsKind.milestone,
          p,
          p.createdAt.add(end.difference(p.createdAt) * 0.6),
          '$reached people answered "${p.question}"',
          key: '${p.id}_$reached',
        );
      }
    }
    final follow = view.bond(p.authorId, BondKind.follow);
    if (follow != null && p.createdAt.isAfter(follow.since)) {
      add(NewsKind.followed, p, p.createdAt, p.question, actor: p.authorId);
    }
  }
  for (final c in view.comments) {
    final poll = view.poll(c.pollId);
    if (poll == null || poll.authorId != view.meId) continue;
    if (c.authorId == view.meId || view.isQuiet(c.authorId)) continue;
    if (view.isReported(c.id)) continue;
    add(
      NewsKind.comment,
      poll,
      c.createdAt,
      c.body,
      actor: c.authorId,
      key: c.id,
    );
  }
  return items..sort((a, b) => b.at.compareTo(a.at));
}
