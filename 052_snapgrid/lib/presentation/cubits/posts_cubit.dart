import 'package:snapgrid/core/core.dart';

import '../../domain/creator.dart';
import '../../domain/post.dart';

class PostsCubit extends CollectionCubit<Post> {
  PostsCubit(super.repository);

  void toggleLike(String id) =>
      _change(id, (p) => p.copyWith(isLiked: !p.isLiked));

  void comment(String id, String text, {String? replyToId}) {
    if (text.trim().isEmpty) return;
    _change(
      id,
      (p) => p.withComment(
        Comment(
          id: newId(),
          authorId: me,
          text: text,
          at: DateTime.now(),
          replyToId: replyToId,
        ),
      ),
    );
  }

  void toggleCommentLike(String id, String commentId) => _change(
    id,
    (p) => p.copyWith(
      comments: [
        for (final c in p.comments) c.id == commentId ? c.toggleLike() : c,
      ],
    ),
  );

  void deleteComment(String id, Comment comment) => _change(
    id,
    (p) => p.canDeleteComment(comment) ? p.withoutComment(comment.id) : p,
  );

  /// Puts back the comments an undo refers to.
  void restoreComments(String id, List<Comment> comments) =>
      _change(id, (p) => p.copyWith(comments: comments));

  void setArchived(String id, {required bool value}) =>
      _change(id, (p) => p.copyWith(isArchived: value, isPinned: false));

  void toggleComments(String id) =>
      _change(id, (p) => p.copyWith(commentsOff: !p.commentsOff));

  /// Pins to the top of the profile. Returns false when the limit is reached.
  bool togglePin(String id) {
    final pinned = items.where((p) => p.isMine && p.isPinned && p.id != id);
    final post = byId(id);
    if (post == null) return false;
    if (!post.isPinned && pinned.length >= Post.maxPinned) return false;
    _change(id, (p) => p.copyWith(isPinned: !p.isPinned));
    return true;
  }

  void _change(String id, Post Function(Post post) change) {
    final post = byId(id);
    if (post != null) update(change(post));
  }
}

/// Unfinished posts, kept apart from published ones.
class DraftsCubit extends CollectionCubit<Post> {
  DraftsCubit(super.repository);
}
