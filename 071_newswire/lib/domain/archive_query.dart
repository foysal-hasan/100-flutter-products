import 'package:newswire/core/core.dart';

import 'article.dart';

enum ArticleSort {
  relevance('Best match'),
  newest('Newest'),
  oldest('Oldest'),
  shortest('Shortest');

  const ArticleSort(this.label);

  final String label;
}

enum Period {
  any('Any time', null),
  day('24 hours', 1),
  threeDays('3 days', 3),
  week('Week', 7);

  const Period(this.label, this.days);

  final String label;
  final int? days;
}

/// A search over the archive.
class ArchiveQuery extends Equatable {
  const ArchiveQuery({
    this.text = '',
    this.sections = const {},
    this.period = Period.any,
    this.sort = ArticleSort.relevance,
    this.unreadOnly = false,
  });

  final String text;

  /// Empty means every section.
  final Set<NewsCategory> sections;
  final Period period;
  final ArticleSort sort;
  final bool unreadOnly;

  int get filterCount =>
      (sections.isEmpty ? 0 : 1) +
      (period == Period.any ? 0 : 1) +
      (unreadOnly ? 1 : 0);

  bool get isIdle => text.trim().isEmpty && filterCount == 0;

  ArchiveQuery copyWith({
    String? text,
    Set<NewsCategory>? sections,
    Period? period,
    ArticleSort? sort,
    bool? unreadOnly,
  }) => ArchiveQuery(
    text: text ?? this.text,
    sections: sections ?? this.sections,
    period: period ?? this.period,
    sort: sort ?? this.sort,
    unreadOnly: unreadOnly ?? this.unreadOnly,
  );

  ArchiveQuery clearFilters() => ArchiveQuery(text: text, sort: sort);

  /// Headline matches outrank topic, summary and body matches.
  int _rank(Article a) {
    final q = text.trim().toLowerCase();
    if (a.headline.toLowerCase().contains(q)) return 3;
    if (a.topics.any((t) => t.toLowerCase() == q)) return 2;
    return a.matches(q) ? 1 : 0;
  }

  List<Article> run(
    List<Article> articles, {
    required bool Function(String articleId) isRead,
    required DateTime now,
  }) {
    final hits = edition(articles).where((a) {
      final days = period.days;
      return (text.trim().isEmpty || a.mentions(text)) &&
          (sections.isEmpty || sections.contains(a.category)) &&
          (days == null || now.difference(a.publishedAt).inHours < days * 24) &&
          (!unreadOnly || !isRead(a.id));
    }).toList();
    return switch (sort) {
      ArticleSort.newest => hits,
      ArticleSort.oldest => hits.reversed.toList(),
      ArticleSort.shortest =>
        hits..sort((a, b) => a.readingMinutes.compareTo(b.readingMinutes)),
      ArticleSort.relevance =>
        text.trim().isEmpty
            ? hits
            : (hits..sort((a, b) {
                final byRank = _rank(b).compareTo(_rank(a));
                return byRank != 0
                    ? byRank
                    : b.publishedAt.compareTo(a.publishedAt);
              })),
    };
  }

  @override
  List<Object?> get props => [text, sections, period, sort, unreadOnly];
}
