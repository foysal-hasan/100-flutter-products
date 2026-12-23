import 'package:threadly/core/core.dart';

import 'ballot.dart';
import 'writer.dart';

enum ReplyRule {
  everyone('Everyone', 'Anyone can reply'),
  following('People you follow', 'Only people the author follows can reply'),
  mentioned('People you mention', 'Only people named in the note can reply');

  const ReplyRule(this.label, this.notice);

  final String label;
  final String notice;
}

/// Someone who liked or reposted a note.
class Mark extends Equatable {
  const Mark({required this.by, required this.at});

  final String by;
  final DateTime at;

  @override
  List<Object?> get props => [by, at];
}

/// Earlier wording of an edited note.
class Revision extends Equatable {
  const Revision({required this.body, required this.at});

  final String body;

  /// When this wording was published.
  final DateTime at;

  @override
  List<Object?> get props => [body, at];
}

class Note extends Entity {
  const Note({
    required this.id,
    required this.authorId,
    required this.body,
    required this.postedAt,
    this.parentId,
    this.quoteId,
    this.ballot,
    this.warning = '',
    this.replyRule = ReplyRule.everyone,
    this.likes = 0,
    this.reposts = 0,
    this.isLiked = false,
    this.isReposted = false,
    this.isBookmarked = false,
    this.isPinned = false,
    this.isHidden = false,
    this.recentLikes = const [],
    this.recentReposts = const [],
    this.revisions = const [],
  });

  static const maxLength = 280;
  static const maxParts = 10;
  static const editWindow = Duration(minutes: 30);

  @override
  final String id;
  final String authorId;
  final String body;
  final DateTime postedAt;

  /// Note this one replies to; null for top-level notes.
  final String? parentId;
  final String? quoteId;
  final Ballot? ballot;

  /// Reason to keep the text covered until tapped; empty for none.
  final String warning;
  final ReplyRule replyRule;

  /// Counts from others.
  final int likes;
  final int reposts;
  final bool isLiked;
  final bool isReposted;
  final bool isBookmarked;
  final bool isPinned;

  /// Reply tucked away by the author of the thread.
  final bool isHidden;

  /// Named samples of [likes] and [reposts].
  final List<Mark> recentLikes;
  final List<Mark> recentReposts;

  /// Oldest first; empty when never edited.
  final List<Revision> revisions;

  bool get isMine => authorId == me;
  int get likeCount => likes + (isLiked ? 1 : 0);
  int get repostCount => reposts + (isReposted ? 1 : 0);
  bool get isEdited => revisions.isNotEmpty;

  /// Votes cannot survive a change of the question.
  bool canEdit(DateTime now) =>
      isMine && ballot == null && now.difference(postedAt) <= editWindow;

  Note edit(String text, DateTime now) {
    final next = text.trim();
    if (!canEdit(now) || !canPublish(next) || next == body) return this;
    return copyWith(
      body: next,
      revisions: [
        ...revisions,
        Revision(body: body, at: revisions.isEmpty ? postedAt : now),
      ],
    );
  }

  /// Whether the signed-in user may reply.
  bool canReply({required Writer? author, required String handle}) =>
      isMine ||
      switch (replyRule) {
        ReplyRule.everyone => true,
        ReplyRule.following => author?.followsMeSince != null,
        ReplyRule.mentioned => mentionsHandle(body, handle),
      };

  Note copyWith({
    String? body,
    Ballot? ballot,
    ReplyRule? replyRule,
    bool? isLiked,
    bool? isReposted,
    bool? isBookmarked,
    bool? isPinned,
    bool? isHidden,
    List<Revision>? revisions,
  }) => Note(
    id: id,
    authorId: authorId,
    body: body ?? this.body,
    postedAt: postedAt,
    parentId: parentId,
    quoteId: quoteId,
    ballot: ballot ?? this.ballot,
    warning: warning,
    replyRule: replyRule ?? this.replyRule,
    likes: likes,
    reposts: reposts,
    isLiked: isLiked ?? this.isLiked,
    isReposted: isReposted ?? this.isReposted,
    isBookmarked: isBookmarked ?? this.isBookmarked,
    isPinned: isPinned ?? this.isPinned,
    isHidden: isHidden ?? this.isHidden,
    recentLikes: recentLikes,
    recentReposts: recentReposts,
    revisions: revisions ?? this.revisions,
  );

  @override
  List<Object?> get props => [
    id,
    authorId,
    body,
    postedAt,
    parentId,
    quoteId,
    ballot,
    warning,
    replyRule,
    likes,
    reposts,
    isLiked,
    isReposted,
    isBookmarked,
    isPinned,
    isHidden,
    recentLikes,
    recentReposts,
    revisions,
  ];
}

/// Characters left for [text]; negative when over the limit.
int remainingCharacters(String text) =>
    Note.maxLength - text.trim().characters.length;

bool canPublish(String text) =>
    text.trim().isNotEmpty && remainingCharacters(text) >= 0;

/// Lowercase hashtags in [text], without the `#`.
Set<String> tagsIn(String text) => {
  for (final match in RegExp(r'#(\w+)').allMatches(text))
    match.group(1)!.toLowerCase(),
};

bool mentionsHandle(String text, String handle) =>
    handle.isNotEmpty &&
    RegExp('@${RegExp.escape(handle)}(?!\\w)').hasMatch(text.toLowerCase());
