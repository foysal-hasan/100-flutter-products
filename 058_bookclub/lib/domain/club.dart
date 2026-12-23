import 'package:bookclub/core/core.dart';

import 'book.dart';

/// Read up to [page] by [due].
class Milestone extends Equatable {
  const Milestone(this.page, this.due);

  final int page;
  final DateTime due;

  @override
  List<Object?> get props => [page, due];
}

class Club extends Entity {
  const Club({
    required this.id,
    required this.name,
    required this.about,
    required this.genre,
    required this.color,
    required this.bookId,
    required this.hostId,
    this.memberIds = const [],
    this.otherMembers = 0,
    this.joined = false,
    this.plan = const [],
    this.pastBookIds = const [],
  });

  @override
  final String id;
  final String name;
  final String about;
  final String genre;
  final Color color;
  final String bookId;
  final String hostId;

  /// Members with a public profile; [otherMembers] is the full count without
  /// the signed-in user.
  final List<String> memberIds;
  final int otherMembers;
  final bool joined;

  /// Reading plan for the current book, in date order.
  final List<Milestone> plan;
  final List<String> pastBookIds;

  int get members => otherMembers + (joined ? 1 : 0);

  Club copyWith({
    String? name,
    String? about,
    String? genre,
    Color? color,
    String? bookId,
    bool? joined,
    List<Milestone>? plan,
    List<String>? pastBookIds,
  }) => Club(
    id: id,
    name: name ?? this.name,
    about: about ?? this.about,
    genre: genre ?? this.genre,
    color: color ?? this.color,
    bookId: bookId ?? this.bookId,
    hostId: hostId,
    memberIds: memberIds,
    otherMembers: otherMembers,
    joined: joined ?? this.joined,
    plan: plan ?? this.plan,
    pastBookIds: pastBookIds ?? this.pastBookIds,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    about,
    genre,
    color,
    bookId,
    hostId,
    memberIds,
    otherMembers,
    joined,
    plan,
    pastBookIds,
  ];
}

/// Splits [pages] into equal weekly steps from [start]. The last step always
/// ends on the final page.
List<Milestone> weeklyPlan(int pages, int weeks, DateTime start) => [
  for (var i = 1; i <= weeks; i++)
    Milestone(
      i == weeks ? pages : (pages * i / weeks).round(),
      DateTime(start.year, start.month, start.day + 7 * i),
    ),
];

enum PlanState { none, ahead, onTrack, behind, done }

typedef PlanStatus = ({PlanState state, Milestone? next, int pagesOff});

/// Compares [page] with the plan. A reader is behind once a past milestone is
/// not reached, and ahead when the next one is already done.
PlanStatus planStatus(List<Milestone> plan, int page, DateTime now) {
  if (plan.isEmpty) return (state: PlanState.none, next: null, pagesOff: 0);
  if (page >= plan.last.page) {
    return (state: PlanState.done, next: null, pagesOff: 0);
  }
  final missed = plan
      .where((m) => m.due.dateOnly.isBefore(now.dateOnly) && m.page > page)
      .lastOrNull;
  if (missed != null) {
    return (
      state: PlanState.behind,
      next: missed,
      pagesOff: missed.page - page,
    );
  }
  final next = plan.firstWhere(
    (m) => !m.due.dateOnly.isBefore(now.dateOnly),
    orElse: () => plan.last,
  );
  return page >= next.page
      ? (state: PlanState.ahead, next: next, pagesOff: page - next.page)
      : (state: PlanState.onTrack, next: next, pagesOff: next.page - page);
}

class ClubPost extends Entity {
  const ClubPost({
    required this.id,
    required this.clubId,
    required this.bookId,
    required this.authorId,
    required this.body,
    required this.page,
    required this.createdAt,
    this.parentId,
    this.otherLikes = 0,
    this.liked = false,
  });

  @override
  final String id;
  final String clubId;
  final String bookId;
  final String authorId;
  final String body;

  /// Page the author had reached, used to hide spoilers.
  final int page;
  final DateTime createdAt;

  /// Set for replies; there is one level of them.
  final String? parentId;
  final int otherLikes;
  final bool liked;

  int get likes => otherLikes + (liked ? 1 : 0);

  bool isSpoilerFor(String readerId, int readerPage) =>
      authorId != readerId && page > readerPage;

  ClubPost toggleLike() => ClubPost(
    id: id,
    clubId: clubId,
    bookId: bookId,
    authorId: authorId,
    body: body,
    page: page,
    createdAt: createdAt,
    parentId: parentId,
    otherLikes: otherLikes,
    liked: !liked,
  );

  @override
  List<Object?> get props => [
    id,
    clubId,
    bookId,
    authorId,
    body,
    page,
    createdAt,
    parentId,
    otherLikes,
    liked,
  ];
}

/// A book proposed as the club's next read.
class Nomination extends Entity {
  const Nomination({
    required this.id,
    required this.clubId,
    required this.bookId,
    required this.byId,
    required this.pitch,
    required this.createdAt,
    this.otherVotes = 0,
    this.voted = false,
  });

  @override
  final String id;
  final String clubId;
  final String bookId;
  final String byId;
  final String pitch;
  final DateTime createdAt;
  final int otherVotes;
  final bool voted;

  int get votes => otherVotes + (voted ? 1 : 0);

  Nomination withVote({required bool voted}) => Nomination(
    id: id,
    clubId: clubId,
    bookId: bookId,
    byId: byId,
    pitch: pitch,
    createdAt: createdAt,
    otherVotes: otherVotes,
    voted: voted,
  );

  @override
  List<Object?> get props => [
    id,
    clubId,
    bookId,
    byId,
    pitch,
    createdAt,
    otherVotes,
    voted,
  ];
}

const maxNominationVotes = 2;

/// Most votes first; earlier nominations win ties.
List<Nomination> rankNominations(Iterable<Nomination> items) =>
    items.toList()..sort((a, b) {
      final byVotes = b.votes.compareTo(a.votes);
      return byVotes != 0 ? byVotes : a.createdAt.compareTo(b.createdAt);
    });

/// Null when another vote is allowed in this club.
String? voteProblem(Nomination item, Iterable<Nomination> clubItems) {
  if (item.voted) return null;
  final used = clubItems.where((n) => n.voted).length;
  return used >= maxNominationVotes
      ? 'You have $maxNominationVotes votes. Take one back first.'
      : null;
}

/// Null when [book] can be nominated for [club].
String? nominationProblem(
  Book book,
  Club club,
  Iterable<Nomination> clubItems,
  String byId,
) {
  if (book.id == club.bookId) return 'The club is reading this now';
  if (club.pastBookIds.contains(book.id)) return 'The club has read this';
  if (clubItems.any((n) => n.bookId == book.id)) return 'Already nominated';
  if (clubItems.where((n) => n.byId == byId).length >= 2) {
    return 'You can nominate two books at a time';
  }
  return null;
}
