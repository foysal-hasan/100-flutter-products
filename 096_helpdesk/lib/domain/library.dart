import 'package:helpdesk/core/core.dart';

import 'people.dart';
import 'ticket.dart';

/// Canned reply. `{customer}`, `{ticket}` and `{agent}` are filled in on use.
class Macro extends Entity {
  const Macro({
    required this.id,
    required this.title,
    required this.body,
    this.topic,
    this.statusAfter,
    this.uses = 0,
  });

  @override
  final String id;
  final String title;
  final String body;

  /// Null applies to every topic.
  final Topic? topic;

  /// Status the ticket moves to once the reply is sent.
  final TicketStatus? statusAfter;
  final int uses;

  static const placeholders = ['{customer}', '{ticket}', '{agent}'];

  String render({
    required String customer,
    required String ticket,
    required String agent,
  }) => body
      .replaceAll('{customer}', customer.split(' ').first)
      .replaceAll('{ticket}', '#$ticket')
      .replaceAll('{agent}', agent.split(' ').first);

  /// Unknown `{words}` in [body], which would reach the customer unfilled.
  static List<String> unknownPlaceholders(String body) => RegExp(r'\{[^}]*\}')
      .allMatches(body)
      .map((m) => m.group(0)!)
      .where((p) => !placeholders.contains(p))
      .toSet()
      .toList();

  Macro used() => Macro(
    id: id,
    title: title,
    body: body,
    topic: topic,
    statusAfter: statusAfter,
    uses: uses + 1,
  );

  @override
  List<Object?> get props => [id, title, body, topic, statusAfter, uses];
}

class Article extends Entity {
  const Article({
    required this.id,
    required this.title,
    required this.body,
    required this.topic,
    required this.authorId,
    required this.updatedAt,
    this.published = false,
    this.helpful = 0,
    this.unhelpful = 0,
  });

  @override
  final String id;
  final String title;
  final String body;
  final Topic topic;
  final String authorId;
  final DateTime updatedAt;
  final bool published;
  final int helpful;
  final int unhelpful;

  int get votes => helpful + unhelpful;

  /// Share of readers the article helped, null before the first vote.
  double? get helpfulness => votes == 0 ? null : helpful / votes;

  /// Untouched for half a year or disliked by most readers.
  bool needsReview(DateTime now) =>
      published &&
      (now.difference(updatedAt).inDays > 180 ||
          (votes >= 10 && helpfulness! < 0.5));

  Article copyWith({
    String? title,
    String? body,
    Topic? topic,
    DateTime? updatedAt,
    bool? published,
    int? helpful,
    int? unhelpful,
  }) => Article(
    id: id,
    title: title ?? this.title,
    body: body ?? this.body,
    topic: topic ?? this.topic,
    authorId: authorId,
    updatedAt: updatedAt ?? this.updatedAt,
    published: published ?? this.published,
    helpful: helpful ?? this.helpful,
    unhelpful: unhelpful ?? this.unhelpful,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    body,
    topic,
    authorId,
    updatedAt,
    published,
    helpful,
    unhelpful,
  ];
}

/// Published articles that share the most words with [subject], best first.
List<Article> relatedArticles(String subject, List<Article> articles) {
  Set<String> words(String text) => text
      .toLowerCase()
      .split(RegExp('[^a-z0-9]+'))
      .where((w) => w.length > 3)
      .toSet();
  final wanted = words(subject);
  int score(Article a) =>
      words(a.title).intersection(wanted).length * 2 +
      words(a.body).intersection(wanted).length;
  return articles.where((a) => a.published && score(a) > 0).toList()
    ..sort((a, b) => score(b).compareTo(score(a)));
}
