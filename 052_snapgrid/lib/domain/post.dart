import 'package:snapgrid/core/core.dart';

import 'creator.dart';
import 'photo.dart';

enum Audience {
  everyone('Everyone'),
  closeFriends('Close friends');

  const Audience(this.label);

  final String label;
}

class Comment extends Equatable {
  const Comment({
    required this.id,
    required this.authorId,
    required this.text,
    required this.at,
    this.replyToId,
    this.likes = 0,
    this.isLiked = false,
  });

  final String id;
  final String authorId;
  final String text;
  final DateTime at;

  /// Top-level comment this one answers.
  final String? replyToId;

  /// Likes from others.
  final int likes;
  final bool isLiked;

  int get likeCount => likes + (isLiked ? 1 : 0);

  Comment toggleLike() => Comment(
    id: id,
    authorId: authorId,
    text: text,
    at: at,
    replyToId: replyToId,
    likes: likes,
    isLiked: !isLiked,
  );

  @override
  List<Object?> get props => [
    id,
    authorId,
    text,
    at,
    replyToId,
    likes,
    isLiked,
  ];
}

class Like extends Equatable {
  const Like({required this.by, required this.at});

  final String by;
  final DateTime at;

  @override
  List<Object?> get props => [by, at];
}

class Post extends Entity {
  const Post({
    required this.id,
    required this.authorId,
    required this.photos,
    required this.postedAt,
    this.caption = '',
    this.place = '',
    this.altText = '',
    this.audience = Audience.everyone,
    this.likes = 0,
    this.isLiked = false,
    this.recentLikes = const [],
    this.comments = const [],
    this.commentsOff = false,
    this.isArchived = false,
    this.isPinned = false,
    this.editedAt,
  });

  static const maxPhotos = 5;
  static const maxCaption = 300;
  static const maxPinned = 3;

  @override
  final String id;
  final String authorId;

  /// One to [maxPhotos] photos, shown as a carousel.
  final List<Photo> photos;
  final DateTime postedAt;
  final String caption;
  final String place;

  /// Description for people who cannot see the photo.
  final String altText;
  final Audience audience;

  /// Likes from others.
  final int likes;
  final bool isLiked;

  /// Named likes, newest first; a sample of [likes].
  final List<Like> recentLikes;
  final List<Comment> comments;
  final bool commentsOff;
  final bool isArchived;
  final bool isPinned;
  final DateTime? editedAt;

  bool get isMine => authorId == me;
  int get likeCount => likes + (isLiked ? 1 : 0);
  Set<String> get tags => tagsIn(caption);
  String get description => altText.isNotEmpty
      ? altText
      : 'Photo of ${photos.first.scene.label.toLowerCase()}'
            '${place.isEmpty ? '' : ' at $place'}';

  Post copyWith({
    List<Photo>? photos,
    String? caption,
    String? place,
    String? altText,
    Audience? audience,
    bool? isLiked,
    List<Comment>? comments,
    bool? commentsOff,
    bool? isArchived,
    bool? isPinned,
    DateTime? editedAt,
    DateTime? postedAt,
  }) => Post(
    id: id,
    authorId: authorId,
    photos: photos ?? this.photos,
    postedAt: postedAt ?? this.postedAt,
    caption: caption ?? this.caption,
    place: place ?? this.place,
    altText: altText ?? this.altText,
    audience: audience ?? this.audience,
    likes: likes,
    isLiked: isLiked ?? this.isLiked,
    recentLikes: recentLikes,
    comments: comments ?? this.comments,
    commentsOff: commentsOff ?? this.commentsOff,
    isArchived: isArchived ?? this.isArchived,
    isPinned: isPinned ?? this.isPinned,
    editedAt: editedAt ?? this.editedAt,
  );

  /// Adds a comment. A reply to a reply attaches to the same top comment, so
  /// threads stay two levels deep.
  Post withComment(Comment comment) {
    if (commentsOff) return this;
    final parent = comments.where((c) => c.id == comment.replyToId).firstOrNull;
    return copyWith(
      comments: [
        ...comments,
        Comment(
          id: comment.id,
          authorId: comment.authorId,
          text: comment.text.trim(),
          at: comment.at,
          replyToId: parent?.replyToId ?? parent?.id,
        ),
      ],
    );
  }

  /// Removes a comment together with its replies.
  Post withoutComment(String commentId) => copyWith(
    comments: comments
        .where((c) => c.id != commentId && c.replyToId != commentId)
        .toList(),
  );

  bool canDeleteComment(Comment comment) => isMine || comment.authorId == me;

  @override
  List<Object?> get props => [
    id,
    authorId,
    photos,
    postedAt,
    caption,
    place,
    altText,
    audience,
    likes,
    isLiked,
    recentLikes,
    comments,
    commentsOff,
    isArchived,
    isPinned,
    editedAt,
  ];
}

/// Lowercase hashtags in [text], without the `#`.
Set<String> tagsIn(String text) => {
  for (final match in RegExp(r'#([A-Za-z0-9_]+)').allMatches(text))
    match.group(1)!.toLowerCase(),
};

/// Hides comments that contain any of the comma-separated [words].
List<Comment> withoutHiddenWords(List<Comment> comments, String words) {
  final hidden = words
      .toLowerCase()
      .split(',')
      .map((w) => w.trim())
      .where((w) => w.isNotEmpty)
      .toList();
  return comments.where((c) {
    if (c.authorId == me) return true;
    final text = c.text.toLowerCase();
    return !hidden.any(
      (w) => RegExp(
        '(^|[^a-z0-9])${RegExp.escape(w)}([^a-z0-9]|\$)',
      ).hasMatch(text),
    );
  }).toList();
}
