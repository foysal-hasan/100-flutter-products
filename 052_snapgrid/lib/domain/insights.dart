import 'package:snapgrid/core/core.dart';

import 'creator.dart';
import 'post.dart';

/// How the signed-in user's posts of the last [days] days performed.
class Insights extends Equatable {
  const Insights._({
    required this.posts,
    required this.likes,
    required this.comments,
    required this.newFollowers,
    required this.engagement,
    required this.byWeekday,
    required this.top,
    required this.tags,
  });

  factory Insights.of({
    required Iterable<Post> posts,
    required Iterable<Creator> creators,
    required int followers,
    required int days,
    required DateTime now,
  }) {
    final since = DateTime(now.year, now.month, now.day - days + 1);
    final mine = posts
        .where((p) => p.isMine && !p.isArchived && !p.postedAt.isBefore(since))
        .toList();
    final likes = mine.fold<int>(0, (sum, p) => sum + p.likes);
    final comments = mine.fold<int>(0, (sum, p) => sum + _others(p));
    final weekday = List.generate(7, (_) => <int>[]);
    final tags = <String, List<int>>{};
    for (final p in mine) {
      weekday[p.postedAt.weekday - 1].add(p.likes);
      for (final tag in p.tags) {
        tags.putIfAbsent(tag, () => []).add(p.likes);
      }
    }
    double mean(List<int> v) =>
        v.isEmpty ? 0 : v.fold<int>(0, (a, b) => a + b) / v.length;
    return Insights._(
      posts: mine.length,
      likes: likes,
      comments: comments,
      newFollowers: creators
          .where((c) => !(c.followsMeSince?.isBefore(since) ?? true))
          .length,
      engagement: mine.isEmpty || followers == 0
          ? 0
          : (likes + comments) / mine.length / followers,
      byWeekday: [for (final values in weekday) mean(values)],
      top: [...mine]..sort((a, b) => b.likes.compareTo(a.likes)),
      tags: [for (final e in tags.entries) (e.key, mean(e.value))]
        ..sort((a, b) => b.$2.compareTo(a.$2)),
    );
  }

  static int _others(Post post) =>
      post.comments.where((c) => c.authorId != me).length;

  final int posts;
  final int likes;
  final int comments;
  final int newFollowers;

  /// Average likes and comments per post, divided by followers.
  final double engagement;

  /// Average likes of posts from Monday to Sunday.
  final List<double> byWeekday;

  /// Most liked first.
  final List<Post> top;

  /// Tags with the average likes of posts that use them, best first.
  final List<(String, double)> tags;

  /// Best weekday from 0 (Monday), or null without posts.
  int? get bestWeekday {
    if (posts == 0) return null;
    var best = 0;
    for (var i = 1; i < 7; i++) {
      if (byWeekday[i] > byWeekday[best]) best = i;
    }
    return best;
  }

  @override
  List<Object?> get props => [
    posts,
    likes,
    comments,
    newFollowers,
    engagement,
    byWeekday,
    top,
    tags,
  ];
}
