import 'package:pollster/core/core.dart';

enum PollCategory {
  food('Food', Icons.local_pizza_rounded, Color(0xFFEA580C)),
  tech('Tech', Icons.memory_rounded, Color(0xFF0E7490)),
  sport('Sport', Icons.sports_soccer_rounded, Color(0xFF15803D)),
  film('Film', Icons.movie_rounded, Color(0xFFBE185D)),
  life('Life', Icons.wb_sunny_rounded, Color(0xFF7C3AED)),
  travel('Travel', Icons.flight_rounded, Color(0xFF2563EB));

  const PollCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

enum PollType {
  single('One answer', 'Pick a side', Icons.radio_button_checked_rounded),
  multiple('Several answers', 'Pick up to a limit', Icons.checklist_rounded),
  ranked('Ranked', 'Order your favourites', Icons.format_list_numbered_rounded);

  const PollType(this.label, this.hint, this.icon);

  final String label;
  final String hint;
  final IconData icon;
}

/// When voters get to see the numbers.
enum Reveal {
  afterVote('After voting'),
  atClose('When it closes');

  const Reveal(this.label);

  final String label;
}

enum AgeBand {
  under25('Under 25'),
  to34('25 to 34'),
  to49('35 to 49'),
  over50('50 and over');

  const AgeBand(this.label);

  final String label;
}

class PollOption extends Equatable {
  const PollOption(this.label, [this.votesByAge = const [0, 0, 0, 0]]);

  final String label;

  /// Votes from everyone except the signed-in user, one entry per [AgeBand].
  final List<int> votesByAge;

  int get votes => votesByAge.fold(0, (sum, n) => sum + n);

  @override
  List<Object?> get props => [label, votesByAge];
}

/// The same ranking submitted by [count] people.
class RankedBallot extends Equatable {
  const RankedBallot(this.order, this.count);

  /// Option indexes, favourite first. May leave options out.
  final List<int> order;
  final int count;

  @override
  List<Object?> get props => [order, count];
}

class Poll extends Entity {
  const Poll({
    required this.id,
    required this.category,
    required this.question,
    required this.options,
    required this.authorId,
    required this.createdAt,
    required this.endsAt,
    this.type = PollType.single,
    this.reveal = Reveal.afterVote,
    this.maxPicks = 1,
    this.ballots = const [],
    this.otherVoters = 0,
    this.myPicks = const [],
    this.myAge,
    this.votedAt,
    this.myGuess,
    this.guessLocked = false,
    this.saved = false,
  });

  @override
  final String id;
  final PollCategory category;
  final String question;
  final List<PollOption> options;
  final String authorId;
  final DateTime createdAt;
  final DateTime endsAt;
  final PollType type;
  final Reveal reveal;

  /// Upper limit for [PollType.multiple].
  final int maxPicks;

  /// Rankings by others, for [PollType.ranked].
  final List<RankedBallot> ballots;

  /// People who voted, without the signed-in user.
  final int otherVoters;

  /// Chosen options. In ranked polls the favourite comes first.
  final List<int> myPicks;

  /// Age band given with the vote, when shared.
  final AgeBand? myAge;
  final DateTime? votedAt;

  /// Option the user expects to win.
  final int? myGuess;

  /// Set once results were visible, so nobody guesses with the answer in view.
  final bool guessLocked;
  final bool saved;

  bool get hasVoted => myPicks.isNotEmpty;
  int get voters => otherVoters + (hasVoted ? 1 : 0);

  bool isOpen(DateTime now) => now.isBefore(endsAt);

  Poll copyWith({
    PollCategory? category,
    String? question,
    List<PollOption>? options,
    DateTime? endsAt,
    PollType? type,
    Reveal? reveal,
    int? maxPicks,
    List<int>? myPicks,
    AgeBand? Function()? myAge,
    DateTime? Function()? votedAt,
    int? Function()? myGuess,
    bool? guessLocked,
    bool? saved,
  }) => Poll(
    id: id,
    category: category ?? this.category,
    question: question ?? this.question,
    options: options ?? this.options,
    authorId: authorId,
    createdAt: createdAt,
    endsAt: endsAt ?? this.endsAt,
    type: type ?? this.type,
    reveal: reveal ?? this.reveal,
    maxPicks: maxPicks ?? this.maxPicks,
    ballots: ballots,
    otherVoters: otherVoters,
    myPicks: myPicks ?? this.myPicks,
    myAge: myAge == null ? this.myAge : myAge(),
    votedAt: votedAt == null ? this.votedAt : votedAt(),
    myGuess: myGuess == null ? this.myGuess : myGuess(),
    guessLocked: guessLocked ?? this.guessLocked,
    saved: saved ?? this.saved,
  );

  @override
  List<Object?> get props => [
    id,
    category,
    question,
    options,
    authorId,
    createdAt,
    endsAt,
    type,
    reveal,
    maxPicks,
    ballots,
    otherVoters,
    myPicks,
    myAge,
    votedAt,
    myGuess,
    guessLocked,
    saved,
  ];
}

class PollComment extends Entity {
  const PollComment({
    required this.id,
    required this.pollId,
    required this.authorId,
    required this.body,
    required this.createdAt,
    this.side,
    this.otherLikes = 0,
    this.liked = false,
  });

  @override
  final String id;
  final String pollId;
  final String authorId;
  final String body;
  final DateTime createdAt;

  /// The writer's first choice, shown as a badge.
  final int? side;
  final int otherLikes;
  final bool liked;

  int get likes => otherLikes + (liked ? 1 : 0);

  PollComment toggleLike() => PollComment(
    id: id,
    pollId: pollId,
    authorId: authorId,
    body: body,
    createdAt: createdAt,
    side: side,
    otherLikes: otherLikes,
    liked: !liked,
  );

  @override
  List<Object?> get props => [
    id,
    pollId,
    authorId,
    body,
    createdAt,
    side,
    otherLikes,
    liked,
  ];
}
