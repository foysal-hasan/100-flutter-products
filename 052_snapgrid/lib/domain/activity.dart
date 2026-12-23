import 'package:snapgrid/core/core.dart';

import 'creator.dart';
import 'post.dart';

enum ActivityKind { like, comment, reply, mention, follow }

class ActivityItem extends Equatable {
  const ActivityItem({
    required this.kind,
    required this.actorIds,
    required this.at,
    this.post,
    this.text = '',
  });

  final ActivityKind kind;

  /// Newest first; several people for grouped likes.
  final List<String> actorIds;
  final DateTime at;
  final Post? post;
  final String text;

  @override
  List<Object?> get props => [kind, actorIds, at, post?.id, text];
}

/// Everything that happened around the signed-in user, newest first. Likes on
/// one post become a single item.
List<ActivityItem> buildActivity({
  required Iterable<Post> posts,
  required Iterable<Creator> creators,
  required String handle,
  required bool Function(String id) isBlocked,
}) {
  final items = <ActivityItem>[
    for (final c in creators)
      if (c.followsMeSince case final since? when !isBlocked(c.id))
        ActivityItem(kind: ActivityKind.follow, actorIds: [c.id], at: since),
  ];
  for (final post in posts) {
    if (post.isMine) {
      final likes = post.recentLikes.where((l) => !isBlocked(l.by)).toList()
        ..sort((a, b) => b.at.compareTo(a.at));
      if (likes.isNotEmpty) {
        items.add(
          ActivityItem(
            kind: ActivityKind.like,
            actorIds: [for (final l in likes) l.by],
            at: likes.first.at,
            post: post,
          ),
        );
      }
    }
    final mine = {
      for (final c in post.comments)
        if (c.authorId == me) c.id,
    };
    for (final c in post.comments) {
      if (c.authorId == me || isBlocked(c.authorId)) continue;
      final kind = mine.contains(c.replyToId)
          ? ActivityKind.reply
          : mentions(c.text, handle)
          ? ActivityKind.mention
          : post.isMine
          ? ActivityKind.comment
          : null;
      if (kind == null) continue;
      items.add(
        ActivityItem(
          kind: kind,
          actorIds: [c.authorId],
          at: c.at,
          post: post,
          text: c.text,
        ),
      );
    }
  }
  return items..sort((a, b) => b.at.compareTo(a.at));
}

bool mentions(String text, String handle) =>
    RegExp('@${RegExp.escape(handle)}(?![a-z0-9_])').hasMatch(text);
