import 'package:pollster/core/core.dart';

import 'ballot.dart';
import 'poll.dart';
import 'tally.dart';

/// How the signed-in user votes, compared with everyone else.
class VoterProfile {
  const VoterProfile({
    required this.votes,
    required this.streak,
    required this.withMajority,
    required this.decided,
    required this.rightGuesses,
    required this.settledGuesses,
    required this.points,
    required this.byCategory,
    required this.votedDays,
    this.boldest,
  });

  final int votes;

  /// Days in a row with a vote, up to today or yesterday.
  final int streak;

  /// Votes that match the current winner, out of [decided] polls that have one.
  final int withMajority;
  final int decided;
  final int rightGuesses;
  final int settledGuesses;
  final int points;
  final Map<PollCategory, int> byCategory;
  final Set<DateTime> votedDays;

  /// The vote with the least company.
  final Poll? boldest;

  double get agreement => decided == 0 ? 0 : withMajority / decided;
  double get accuracy =>
      settledGuesses == 0 ? 0 : rightGuesses / settledGuesses;

  String get title => decided < 3
      ? 'Still a mystery'
      : agreement >= 0.7
      ? 'Voice of the crowd'
      : agreement >= 0.4
      ? 'Independent mind'
      : 'Proud contrarian';
}

/// Counts back from [today]. A day without a vote so far does not break the
/// streak until it is over.
int voteStreak(Set<DateTime> days, DateTime today) {
  var day = today.dateOnly;
  if (!days.contains(day)) day = DateTime(day.year, day.month, day.day - 1);
  var streak = 0;
  while (days.contains(day)) {
    streak++;
    day = DateTime(day.year, day.month, day.day - 1);
  }
  return streak;
}

/// [viewerId] never sees hidden results here: polls that still conceal their
/// numbers are left out of the comparison.
VoterProfile voterProfile(List<Poll> polls, DateTime now, String viewerId) {
  final voted = polls.where((p) => p.hasVoted).toList();
  final days = {for (final p in voted) (p.votedAt ?? p.createdAt).dateOnly};
  final byCategory = <PollCategory, int>{};
  var withMajority = 0;
  var decided = 0;
  Poll? boldest;
  for (final p in voted) {
    byCategory[p.category] = (byCategory[p.category] ?? 0) + 1;
    if (!resultsVisible(p, now, viewerId)) continue;
    final leader = p.leader;
    if (leader != null) {
      decided++;
      if (p.type == PollType.ranked
          ? p.myPicks.first == leader
          : p.myPicks.contains(leader)) {
        withMajority++;
      }
    }
    double share(Poll p) => p.shareOf(p.myPicks.first);
    if (boldest == null || share(p) < share(boldest)) boldest = p;
  }
  final guesses = [for (final p in polls) guessResult(p, now)];
  final right = guesses.where((g) => g == GuessResult.right).length;
  final wrong = guesses.where((g) => g == GuessResult.wrong).length;
  return VoterProfile(
    votes: voted.length,
    streak: voteStreak(days, now),
    withMajority: withMajority,
    decided: decided,
    rightGuesses: right,
    settledGuesses: right + wrong,
    points: polls.fold(0, (sum, p) => sum + guessPoints(p, now)),
    byCategory: byCategory,
    votedDays: days,
    boldest: boldest,
  );
}
