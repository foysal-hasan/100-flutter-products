import 'poll.dart';
import 'tally.dart';

const maxOptions = 6;
const maxRunDays = 30;

/// Whether [viewerId] may see the numbers right now.
bool resultsVisible(Poll poll, DateTime now, String viewerId) {
  if (!poll.isOpen(now) || poll.authorId == viewerId) return true;
  return poll.hasVoted && poll.reveal == Reveal.afterVote;
}

/// Null when [picks] form a valid ballot for [poll], otherwise the reason.
String? ballotProblem(Poll poll, List<int> picks, DateTime now) {
  if (!poll.isOpen(now)) return 'Voting has ended';
  if (picks.isEmpty) return 'Choose an answer first';
  if (picks.toSet().length != picks.length ||
      picks.any((i) => i < 0 || i >= poll.options.length)) {
    return 'This ballot is not valid';
  }
  final limit = pickLimit(poll);
  return picks.length > limit ? 'Choose at most $limit' : null;
}

int pickLimit(Poll poll) => switch (poll.type) {
  PollType.single => 1,
  PollType.multiple => poll.maxPicks,
  PollType.ranked => poll.options.length,
};

/// Casts or replaces the vote. Invalid ballots leave the poll unchanged.
Poll castVote(Poll poll, List<int> picks, DateTime now, {AgeBand? age}) =>
    ballotProblem(poll, picks, now) != null
    ? poll
    : poll.copyWith(
        myPicks: List.unmodifiable(picks),
        myAge: () => age,
        votedAt: () => now,
        guessLocked: true,
      );

/// Takes the vote back. A guess made earlier is void, because the numbers may
/// have been visible since.
Poll withdrawVote(Poll poll, DateTime now) => !poll.isOpen(now)
    ? poll
    : poll.copyWith(
        myPicks: const [],
        myAge: () => null,
        votedAt: () => null,
        myGuess: () => null,
      );

/// Guessing is open until the first vote, and never on your own poll.
bool canGuess(Poll poll, DateTime now, String viewerId) =>
    poll.isOpen(now) &&
    !poll.guessLocked &&
    !poll.hasVoted &&
    poll.authorId != viewerId;

enum GuessResult { none, pending, right, wrong }

GuessResult guessResult(Poll poll, DateTime now) {
  if (poll.myGuess == null) return GuessResult.none;
  if (poll.isOpen(now)) return GuessResult.pending;
  return poll.leader == poll.myGuess ? GuessResult.right : GuessResult.wrong;
}

/// Harder guesses are worth more: ten points per rival answer.
int guessPoints(Poll poll, DateTime now) =>
    guessResult(poll, now) == GuessResult.right
    ? 10 * (poll.options.length - 1)
    : 0;

/// The question and answers can change until somebody else votes.
bool canEditContent(Poll poll, DateTime now) =>
    poll.isOpen(now) && poll.otherVoters == 0;

/// New end after adding [days], or null when that passes the 30-day limit.
DateTime? extendedEnd(Poll poll, int days, DateTime now) {
  if (!poll.isOpen(now)) return null;
  final end = poll.endsAt.add(Duration(days: days));
  return end.difference(poll.createdAt).inDays > maxRunDays ? null : end;
}

/// Error for the answer list of a new poll, or null.
String? optionsProblem(List<String> labels) {
  final filled = [
    for (final l in labels)
      if (l.trim().isNotEmpty) l.trim().toLowerCase(),
  ];
  if (filled.length < 2) return 'Add at least two answers';
  if (filled.toSet().length != filled.length) {
    return 'Answers must be different';
  }
  return null;
}

String timeLeft(DateTime endsAt, DateTime now) {
  final left = endsAt.difference(now);
  if (left <= Duration.zero) return 'Closed';
  if (left.inDays >= 1) return '${left.inDays}d left';
  if (left.inHours >= 1) return '${left.inHours}h left';
  return '${left.inMinutes + 1}m left';
}
