import 'package:newswire/core/core.dart';

import 'article.dart';

/// A named collection of articles.
class ReadingList extends Entity {
  const ReadingList({
    required this.id,
    required this.name,
    required this.articleIds,
    required this.createdAt,
  });

  @override
  final String id;
  final String name;
  final List<String> articleIds;
  final DateTime createdAt;

  bool contains(String articleId) => articleIds.contains(articleId);

  /// Adds the article at the front, or removes it when present.
  ReadingList toggle(String articleId) => copyWith(
    articleIds: contains(articleId)
        ? articleIds.where((id) => id != articleId).toList()
        : [articleId, ...articleIds],
  );

  ReadingList copyWith({String? name, List<String>? articleIds}) => ReadingList(
    id: id,
    name: name ?? this.name,
    articleIds: articleIds ?? this.articleIds,
    createdAt: createdAt,
  );

  /// Validates a new or changed name against the [existing] lists.
  static String? validateName(
    String? value,
    List<ReadingList> existing, {
    String? editingId,
  }) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Give the list a name';
    if (name.length > 32) return 'Use 32 characters or fewer';
    final taken = existing.any(
      (l) => l.id != editingId && l.name.toLowerCase() == name.toLowerCase(),
    );
    return taken ? 'You already have a list called "$name"' : null;
  }

  @override
  List<Object?> get props => [id, name, articleIds, createdAt];
}

enum HighlightColor { amber, green, blue }

/// A marked paragraph with an optional note.
class Highlight extends Entity {
  const Highlight({
    required this.id,
    required this.articleId,
    required this.paragraph,
    required this.color,
    required this.createdAt,
    this.note = '',
  });

  @override
  final String id;
  final String articleId;

  /// Index into [Article.paragraphs].
  final int paragraph;
  final HighlightColor color;
  final String note;
  final DateTime createdAt;

  Highlight copyWith({HighlightColor? color, String? note}) => Highlight(
    id: id,
    articleId: articleId,
    paragraph: paragraph,
    color: color ?? this.color,
    note: note ?? this.note,
    createdAt: createdAt,
  );

  /// The marked text, or an empty string if the article was since shortened.
  String quoteFrom(Article article) => paragraph < article.paragraphs.length
      ? article.paragraphs[paragraph]
      : '';

  @override
  List<Object?> get props => [id, articleId, paragraph, color, note, createdAt];
}

/// Highlights as Markdown, grouped by article in the given order.
String highlightsToMarkdown(
  List<Highlight> highlights,
  List<Article> articles,
) {
  final buffer = StringBuffer('# My Newswire highlights\n');
  for (final article in articles) {
    final own = highlights.where((h) => h.articleId == article.id).toList()
      ..sort((a, b) => a.paragraph.compareTo(b.paragraph));
    if (own.isEmpty) continue;
    buffer.write('\n## ${article.headline}\n${article.author}\n');
    for (final h in own) {
      buffer.write('\n> ${h.quoteFrom(article)}\n');
      if (h.note.isNotEmpty) buffer.write('\n${h.note}\n');
    }
  }
  return buffer.toString();
}
