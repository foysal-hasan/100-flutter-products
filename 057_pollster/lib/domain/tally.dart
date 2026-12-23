import 'poll.dart';

/// Live numbers of a poll, the signed-in user's vote included.
extension PollTally on Poll {
  /// Votes per option. Ranked polls count first choices.
  int votesFor(int index) => type == PollType.ranked
      ? ballots.fold(
              0,
              (sum, b) => sum + (b.order.firstOrNull == index ? b.count : 0),
            ) +
            (myPicks.firstOrNull == index ? 1 : 0)
      : options[index].votes + (myPicks.contains(index) ? 1 : 0);

  /// Share of voters who chose [index]. Several-answer polls can exceed 100%
  /// in total.
  double shareOf(int index) => voters == 0 ? 0 : votesFor(index) / voters;

  /// Winner so far, or null without votes or with a tie for first. Ranked
  /// polls use the instant runoff.
  int? get leader {
    if (type == PollType.ranked) return runoff(this).winner;
    final counts = [for (var i = 0; i < options.length; i++) votesFor(i)];
    final best = counts.fold(0, (a, b) => a > b ? a : b);
    if (best == 0 || counts.where((c) => c == best).length > 1) return null;
    return counts.indexOf(best);
  }

  /// Gap between first and second place as a share of voters.
  double get margin {
    if (voters == 0 || options.length < 2) return 0;
    final shares = [for (var i = 0; i < options.length; i++) shareOf(i)]
      ..sort();
    return shares[shares.length - 1] - shares[shares.length - 2];
  }

  /// Votes per option inside one age band.
  List<int> votesInBand(AgeBand band) => [
    for (final (i, o) in options.indexed)
      o.votesByAge[band.index] + (myAge == band && myPicks.contains(i) ? 1 : 0),
  ];
}

class RunoffRound {
  const RunoffRound(this.counts, this.eliminated);

  /// Votes per option still in the race.
  final Map<int, int> counts;

  /// Option dropped after this round; null in the last one.
  final int? eliminated;

  int get active => counts.values.fold(0, (sum, n) => sum + n);
}

class Runoff {
  const Runoff(this.rounds, this.winner);

  final List<RunoffRound> rounds;

  /// Null without ballots or when the final round is tied.
  final int? winner;
}

/// Instant runoff: the option with the fewest votes drops out and its ballots
/// move to their next choice, until one option holds a majority.
///
/// When several options share last place, the one with fewer first choices
/// goes; if that is equal too, the one listed later goes.
Runoff runoff(Poll poll) {
  final ballots = [
    ...poll.ballots,
    if (poll.myPicks.isNotEmpty) RankedBallot(poll.myPicks, 1),
  ];
  final remaining = {for (var i = 0; i < poll.options.length; i++) i};
  final rounds = <RunoffRound>[];
  if (ballots.every((b) => b.count == 0)) return const Runoff([], null);

  Map<int, int> count() {
    final counts = {for (final i in remaining) i: 0};
    for (final b in ballots) {
      final choice = b.order.where(remaining.contains).firstOrNull;
      if (choice != null) counts[choice] = counts[choice]! + b.count;
    }
    return counts;
  }

  while (true) {
    final counts = count();
    final active = counts.values.fold(0, (sum, n) => sum + n);
    final ranked = counts.keys.toList()
      ..sort((a, b) {
        final byVotes = counts[b]!.compareTo(counts[a]!);
        if (byVotes != 0) return byVotes;
        final byFirst = poll.votesFor(b).compareTo(poll.votesFor(a));
        return byFirst != 0 ? byFirst : a.compareTo(b);
      });
    final top = ranked.first;
    if (counts[top]! * 2 > active) {
      rounds.add(RunoffRound(counts, null));
      return Runoff(rounds, top);
    }
    if (remaining.length <= 2) {
      rounds.add(RunoffRound(counts, null));
      return Runoff(rounds, null);
    }
    rounds.add(RunoffRound(counts, ranked.last));
    remaining.remove(ranked.last);
  }
}

/// Plain-text summary for sharing.
String shareText(Poll poll, {required bool showResults}) {
  final lines = [poll.question, ''];
  for (final (i, option) in poll.options.indexed) {
    lines.add(
      showResults
          ? '${(poll.shareOf(i) * 100).round()}%  ${option.label}'
          : '-  ${option.label}',
    );
  }
  lines
    ..add('')
    ..add(
      poll.voters == 1
          ? '1 vote on Pollster'
          : '${poll.voters} votes on Pollster',
    );
  return lines.join('\n');
}
