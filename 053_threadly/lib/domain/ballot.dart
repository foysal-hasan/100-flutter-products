import 'package:threadly/core/core.dart';

class BallotOption extends Equatable {
  const BallotOption(this.label, [this.votes = 0]);

  final String label;

  /// Votes from others.
  final int votes;

  @override
  List<Object?> get props => [label, votes];
}

/// Poll attached to a note. One final vote per person.
class Ballot extends Equatable {
  const Ballot({required this.options, required this.closesAt, this.myVote});

  static const maxOptions = 4;
  static const lengths = <(String, Duration)>[
    ('1 hour', Duration(hours: 1)),
    ('1 day', Duration(days: 1)),
    ('3 days', Duration(days: 3)),
    ('7 days', Duration(days: 7)),
  ];

  final List<BallotOption> options;
  final DateTime closesAt;
  final int? myVote;

  bool isOpen(DateTime now) => now.isBefore(closesAt);

  /// Results stay hidden until they can no longer sway the voter.
  bool showsResults(DateTime now, {required bool isAuthor}) =>
      isAuthor || myVote != null || !isOpen(now);

  int votesFor(int index) => options[index].votes + (myVote == index ? 1 : 0);

  int get total =>
      options.fold<int>(0, (sum, o) => sum + o.votes) +
      (myVote == null ? 0 : 1);

  double share(int index) => total == 0 ? 0 : votesFor(index) / total;

  Ballot vote(int index, DateTime now) =>
      myVote != null || !isOpen(now) || index < 0 || index >= options.length
      ? this
      : Ballot(options: options, closesAt: closesAt, myVote: index);

  @override
  List<Object?> get props => [options, closesAt, myVote];
}

/// Explains why poll [options] cannot be posted, or null when they can.
String? validateBallot(List<String> options) {
  final filled = options.map((o) => o.trim()).where((o) => o.isNotEmpty);
  if (filled.length < 2) return 'Fill in at least two options';
  if (filled.map((o) => o.toLowerCase()).toSet().length != filled.length) {
    return 'Two options are the same';
  }
  return null;
}
