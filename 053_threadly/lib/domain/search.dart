import 'note.dart';
import 'timeline.dart';

enum SearchSort {
  top('Top'),
  latest('Latest');

  const SearchSort(this.label);

  final String label;
}

enum SearchScope {
  everyone('Everyone'),
  followed('People I follow'),
  mine('Me');

  const SearchScope(this.label);

  final String label;
}

/// Words, `#tags` and `from:handle` all have to match.
List<Note> searchNotes(
  Iterable<Note> notes,
  String query, {
  required TimelineRules rules,
  required String Function(String id) handleOf,
  SearchScope scope = SearchScope.everyone,
  SearchSort sort = SearchSort.top,
  bool onlyPolls = false,
}) {
  final words = query.toLowerCase().split(RegExp(r'\s+'))
    ..removeWhere((w) => w.isEmpty);
  bool matches(Note note, String word) {
    if (word.startsWith('from:')) {
      final handle = word.substring(5).replaceFirst('@', '');
      return handleOf(note.authorId) == handle;
    }
    if (word.startsWith('#') && word.length > 1) {
      return tagsIn(note.body).contains(word.substring(1));
    }
    return note.body.toLowerCase().contains(word);
  }

  return notes
      .where(
        (n) =>
            rules.canSee(n) &&
            (!onlyPolls || n.ballot != null) &&
            switch (scope) {
              SearchScope.everyone => true,
              SearchScope.followed => rules.isFollowed(n.authorId),
              SearchScope.mine => n.isMine,
            } &&
            words.every((w) => matches(n, w)),
      )
      .toList()
    ..sort(
      (a, b) => switch (sort) {
        SearchSort.latest => b.postedAt.compareTo(a.postedAt),
        SearchSort.top => (b.likeCount + b.repostCount * 2).compareTo(
          a.likeCount + a.repostCount * 2,
        ),
      },
    );
}

/// Hashtags with the number of notes using them, most used first.
List<(String, int)> trendingTags(Iterable<Note> notes) {
  final counts = <String, int>{};
  for (final note in notes) {
    for (final tag in tagsIn(note.body)) {
      counts[tag] = (counts[tag] ?? 0) + 1;
    }
  }
  return [for (final e in counts.entries) (e.key, e.value)]..sort((a, b) {
    final byCount = b.$2.compareTo(a.$2);
    return byCount != 0 ? byCount : a.$1.compareTo(b.$1);
  });
}
