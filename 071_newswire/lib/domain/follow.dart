import 'package:newswire/core/core.dart';

import 'article.dart';
import 'reading.dart';

enum FollowKind { section, reporter, topic, live, muted }

/// One interest, or one topic to hide when [kind] is [FollowKind.muted].
class Follow extends Entity {
  const Follow(this.kind, this.key);

  final FollowKind kind;
  final String key;

  @override
  String get id => '${kind.name}_$key';

  @override
  List<Object?> get props => [kind, key];
}

/// The reader's interests, and how strongly an article matches them.
class Interests {
  Interests(List<Follow> follows)
    : _keys = {
        for (final kind in FollowKind.values)
          kind: {
            for (final f in follows)
              if (f.kind == kind) f.key,
          },
      };

  final Map<FollowKind, Set<String>> _keys;

  Set<String> of(FollowKind kind) => _keys[kind]!;

  bool follows(FollowKind kind, String key) => of(kind).contains(key);

  bool get isEmpty =>
      FollowKind.values.every((k) => k == FollowKind.muted || of(k).isEmpty);

  bool isMuted(Article a) => a.topics.any(of(FollowKind.muted).contains);

  /// Why [a] is recommended, strongest reason first, or null.
  String? reasonFor(Article a) {
    if (follows(FollowKind.reporter, a.author)) return 'You follow ${a.author}';
    for (final topic in a.topics) {
      if (follows(FollowKind.topic, topic)) return 'Because you follow $topic';
    }
    if (follows(FollowKind.section, a.category.name)) {
      return 'From ${a.category.label}, a section you follow';
    }
    return null;
  }

  double _score(Article a, ReadingLog log, DateTime now) {
    final age = now.difference(a.publishedAt).inHours / 24;
    return (follows(FollowKind.reporter, a.author) ? 3 : 0) +
        a.topics.where(of(FollowKind.topic).contains).length * 2.5 +
        (follows(FollowKind.section, a.category.name) ? 1.5 : 0) +
        (a.isBreaking ? 1 : 0) -
        age -
        (log.isRead(a.id) ? 8 : 0);
  }

  /// Matching articles, best first. Muted topics never appear.
  List<Article> recommend(
    List<Article> articles,
    ReadingLog log, {
    DateTime? now,
  }) {
    final at = now ?? DateTime.now();
    return articles.where((a) => !isMuted(a) && reasonFor(a) != null).toList()
      ..sort((a, b) => _score(b, log, at).compareTo(_score(a, log, at)));
  }
}
