import 'forum.dart';

/// Extra karma when the asker accepts your reply.
const answerBonus = 15;

class CommunityKarma {
  const CommunityKarma(this.communityId, this.points);

  final String communityId;
  final int points;
}

class KarmaReport {
  const KarmaReport({
    required this.fromThreads,
    required this.fromReplies,
    required this.fromAnswers,
    required this.acceptedAnswers,
    required this.byCommunity,
    required this.weekly,
    this.bestThread,
  });

  final int fromThreads;
  final int fromReplies;
  final int fromAnswers;
  final int acceptedAnswers;

  /// Largest share first.
  final List<CommunityKarma> byCommunity;

  /// Posts per week, oldest first, current week last.
  final List<int> weekly;
  final ForumThread? bestThread;

  int get total => fromThreads + fromReplies + fromAnswers;

  Rank get rank => Rank.of(total);
}

enum Rank {
  newcomer('Newcomer', 0),
  regular('Regular', 100),
  contributor('Contributor', 500),
  expert('Expert', 1500),
  legend('Legend', 5000);

  const Rank(this.label, this.from);

  final String label;
  final int from;

  static Rank of(int karma) =>
      values.lastWhere((r) => karma >= r.from, orElse: () => newcomer);

  Rank? get next => this == values.last ? null : values[index + 1];

  /// Progress towards [next], 0 to 1.
  double progress(int karma) {
    final target = next;
    if (target == null) return 1;
    return ((karma - from) / (target.from - from)).clamp(0.0, 1.0);
  }
}

/// Karma of [userId]. People never earn karma from voting on themselves, so
/// [viewerId]'s own vote is left out when it is their post.
KarmaReport karmaReport({
  required String userId,
  required String viewerId,
  required List<ForumThread> threads,
  required List<Reply> replies,
  required DateTime now,
  int weeks = 8,
}) {
  int earned(int base, int vote) => userId == viewerId ? base : base + vote;
  final community = {for (final t in threads) t.id: t.communityId};
  final answers = {
    for (final t in threads)
      if (t.answerId != null && t.authorId != userId) t.answerId!,
  };
  final byCommunity = <String, int>{};
  final weekly = List.filled(weeks, 0);
  void credit(String? communityId, int points, DateTime at) {
    if (communityId != null) {
      byCommunity[communityId] = (byCommunity[communityId] ?? 0) + points;
    }
    final age = now.difference(at).inDays ~/ 7;
    if (age >= 0 && age < weeks) weekly[weeks - 1 - age]++;
  }

  var fromThreads = 0;
  var fromReplies = 0;
  var accepted = 0;
  ForumThread? best;
  for (final t in threads) {
    if (t.authorId != userId || t.removed) continue;
    final points = earned(t.baseScore, t.vote);
    fromThreads += points;
    credit(t.communityId, points, t.createdAt);
    if (best == null || t.score > best.score) best = t;
  }
  for (final r in replies) {
    if (r.authorId != userId || r.isGone) continue;
    final isAnswer = answers.contains(r.id);
    final points = earned(r.baseScore, r.vote);
    fromReplies += points;
    if (isAnswer) accepted++;
    credit(
      community[r.threadId],
      points + (isAnswer ? answerBonus : 0),
      r.createdAt,
    );
  }
  return KarmaReport(
    fromThreads: fromThreads,
    fromReplies: fromReplies,
    fromAnswers: accepted * answerBonus,
    acceptedAnswers: accepted,
    byCommunity: [
      for (final e in byCommunity.entries) CommunityKarma(e.key, e.value),
    ]..sort((a, b) => b.points.compareTo(a.points)),
    weekly: weekly,
    bestThread: best,
  );
}
