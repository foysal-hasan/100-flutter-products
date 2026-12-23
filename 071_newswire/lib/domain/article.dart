import 'package:newswire/core/core.dart';

enum NewsCategory {
  world('World'),
  business('Business'),
  science('Science'),
  technology('Technology'),
  culture('Culture'),
  sport('Sport');

  const NewsCategory(this.label);

  final String label;
}

class Article extends Entity {
  const Article({
    required this.id,
    required this.headline,
    required this.summary,
    required this.paragraphs,
    required this.author,
    required this.category,
    required this.publishedAt,
    this.place = '',
    this.topics = const [],
    this.keyPoints = const [],
    this.isBreaking = false,
    this.isSaved = false,
  });

  @override
  final String id;
  final String headline;
  final String summary;
  final List<String> paragraphs;
  final String author;
  final NewsCategory category;
  final DateTime publishedAt;

  /// Dateline shown before the first paragraph.
  final String place;
  final List<String> topics;
  final List<String> keyPoints;
  final bool isBreaking;
  final bool isSaved;

  static const _wordsPerMinute = 200;

  /// Whole minutes needed to read the piece, at least one.
  int get readingMinutes {
    final words = [
      summary,
      ...paragraphs,
    ].join(' ').split(RegExp(r'\s+')).length;
    return (words / _wordsPerMinute).ceil().clamp(1, 99);
  }

  /// Case-insensitive match on headline, summary, reporter, section, topics
  /// and place. Blank queries match nothing.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return q.isNotEmpty &&
        [
          headline,
          summary,
          author,
          category.label,
          place,
          ...topics,
        ].any((s) => s.toLowerCase().contains(q));
  }

  /// Full-text match, including the body.
  bool mentions(String phrase) {
    final q = phrase.trim().toLowerCase();
    return matches(phrase) ||
        (q.isNotEmpty && paragraphs.any((p) => p.toLowerCase().contains(q)));
  }

  Article copyWith({bool? isSaved}) => Article(
    id: id,
    headline: headline,
    summary: summary,
    paragraphs: paragraphs,
    author: author,
    category: category,
    publishedAt: publishedAt,
    place: place,
    topics: topics,
    keyPoints: keyPoints,
    isBreaking: isBreaking,
    isSaved: isSaved ?? this.isSaved,
  );

  @override
  List<Object?> get props => [
    id,
    headline,
    summary,
    paragraphs,
    author,
    category,
    publishedAt,
    place,
    topics,
    keyPoints,
    isBreaking,
    isSaved,
  ];
}

/// Newest first, optionally limited to one [category].
List<Article> edition(List<Article> articles, {NewsCategory? category}) =>
    articles.where((a) => category == null || a.category == category).toList()
      ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
