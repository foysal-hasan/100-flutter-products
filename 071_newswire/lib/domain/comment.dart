import 'package:newswire/core/core.dart';

import 'article.dart';

class Comment extends Entity {
  const Comment({
    required this.id,
    required this.articleId,
    required this.authorId,
    required this.author,
    required this.at,
    required this.body,
    this.likes = 0,
    this.likedByMe = false,
    this.parentId,
  });

  /// Discussions close this long after publication.
  static const openFor = Duration(days: 3);

  /// Authors may correct a comment for this long.
  static const editWindow = Duration(minutes: 15);
  static const maxLength = 500;

  @override
  final String id;
  final String articleId;
  final String authorId;
  final String author;
  final DateTime at;
  final String body;
  final int likes;
  final bool likedByMe;

  /// The comment this one replies to.
  final String? parentId;

  bool isBy(String? userId) => authorId == userId;

  bool canEdit(String? userId, DateTime now) =>
      isBy(userId) && now.difference(at) <= editWindow;

  static bool isOpen(Article article, DateTime now) =>
      now.difference(article.publishedAt) < openFor;

  static String? validate(String? value) {
    final text = value?.trim() ?? '';
    if (text.length < 3) return 'Write a little more';
    if (text.length > maxLength) return 'Keep it under $maxLength characters';
    if (RegExp('https?://', caseSensitive: false).hasMatch(text)) {
      return 'Links are not allowed in comments';
    }
    final letters = text.replaceAll(RegExp('[^A-Za-z]'), '');
    if (letters.length > 12 && letters == letters.toUpperCase()) {
      return 'Please do not write in capitals';
    }
    return null;
  }

  Comment toggleLike() =>
      _copy(likes: likes + (likedByMe ? -1 : 1), likedByMe: !likedByMe);

  Comment withBody(String body) => _copy(body: body.trim());

  Comment _copy({String? body, int? likes, bool? likedByMe}) => Comment(
    id: id,
    articleId: articleId,
    authorId: authorId,
    author: author,
    at: at,
    body: body ?? this.body,
    likes: likes ?? this.likes,
    likedByMe: likedByMe ?? this.likedByMe,
    parentId: parentId,
  );

  @override
  List<Object?> get props => [
    id,
    articleId,
    authorId,
    author,
    at,
    body,
    likes,
    likedByMe,
    parentId,
  ];
}

enum CommentSort { top, newest }

/// Top-level comments in order, each followed by its replies, oldest first.
List<Comment> threadOf(
  List<Comment> comments,
  String articleId,
  CommentSort sort,
) {
  final own = comments.where((c) => c.articleId == articleId).toList();
  final ids = {for (final c in own) c.id};
  // Replies whose parent was deleted move to the top level.
  final roots = own.where((c) => !ids.contains(c.parentId)).toList()
    ..sort(
      (a, b) => sort == CommentSort.top
          ? b.likes.compareTo(a.likes)
          : b.at.compareTo(a.at),
    );
  return [
    for (final root in roots) ...[
      root,
      ...own.where((c) => c.parentId == root.id).toList()
        ..sort((a, b) => a.at.compareTo(b.at)),
    ],
  ];
}
