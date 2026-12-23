import 'creator.dart';
import 'post.dart';

enum ExploreSort {
  popular('Popular'),
  newest('Newest'),
  discussed('Most discussed');

  const ExploreSort(this.label);

  final String label;

  int compare(Post a, Post b) => switch (this) {
    ExploreSort.popular => b.likeCount.compareTo(a.likeCount),
    ExploreSort.newest => b.postedAt.compareTo(a.postedAt),
    ExploreSort.discussed => b.comments.length.compareTo(a.comments.length),
  };
}

/// Decides which posts the signed-in user may and wants to see.
class FeedRules {
  FeedRules({
    required Iterable<Creator> creators,
    required this.isBlocked,
    required this.isMuted,
    this.followedTags = const {},
  }) : _creators = {for (final c in creators) c.id: c};

  final Map<String, Creator> _creators;
  final bool Function(String id) isBlocked;
  final bool Function(String id) isMuted;
  final Set<String> followedTags;

  /// Permission: archived, blocked and private posts are out of reach.
  bool canSee(Post post) {
    if (post.isMine) return !post.isArchived;
    return !post.isArchived &&
        !isBlocked(post.authorId) &&
        (_creators[post.authorId]?.isVisible ?? false);
  }

  bool _belongsInFeed(Post post) =>
      post.isMine ||
      (_creators[post.authorId]?.isFollowed ?? false) ||
      post.tags.any(followedTags.contains);

  /// Own posts, followed people and followed tags, newest first.
  List<Post> feed(Iterable<Post> posts) =>
      posts
          .where((p) => canSee(p) && _belongsInFeed(p) && !isMuted(p.authorId))
          .toList()
        ..sort(ExploreSort.newest.compare);

  /// Popular posts by people who are not followed yet.
  List<Post> suggestions(Iterable<Post> posts) =>
      posts
          .where((p) => canSee(p) && !_belongsInFeed(p) && !isMuted(p.authorId))
          .toList()
        ..sort(ExploreSort.popular.compare);

  /// People to follow: those who already follow back come first.
  List<Creator> people() =>
      _creators.values
          .where(
            (c) =>
                c.id != me &&
                c.follow == FollowState.none &&
                !isBlocked(c.id) &&
                !isMuted(c.id),
          )
          .toList()
        ..sort((a, b) {
          final back = (b.followsMeSince == null ? 0 : 1).compareTo(
            a.followsMeSince == null ? 0 : 1,
          );
          return back != 0 ? back : b.followers.compareTo(a.followers);
        });
}

/// Pinned first, then newest first.
List<Post> profileOrder(Iterable<Post> posts) => [...posts]
  ..sort((a, b) {
    if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
    return b.postedAt.compareTo(a.postedAt);
  });

/// Tags by number of posts, most used first.
List<(String, int)> trendingTags(Iterable<Post> posts) {
  final counts = <String, int>{};
  for (final post in posts) {
    for (final tag in post.tags) {
      counts[tag] = (counts[tag] ?? 0) + 1;
    }
  }
  return [for (final e in counts.entries) (e.key, e.value)]..sort((a, b) {
    final byCount = b.$2.compareTo(a.$2);
    return byCount != 0 ? byCount : a.$1.compareTo(b.$1);
  });
}
