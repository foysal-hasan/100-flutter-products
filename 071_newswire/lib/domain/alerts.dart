import 'package:newswire/core/core.dart';

import 'article.dart';
import 'comment.dart';
import 'follow.dart';
import 'live_story.dart';

/// A phrase that raises an alert when a new story mentions it.
class KeywordAlert extends Entity {
  const KeywordAlert({
    required this.id,
    required this.phrase,
    this.isEnabled = true,
  });

  @override
  final String id;
  final String phrase;
  final bool isEnabled;

  KeywordAlert copyWith({bool? isEnabled}) => KeywordAlert(
    id: id,
    phrase: phrase,
    isEnabled: isEnabled ?? this.isEnabled,
  );

  static String? validate(String? value, List<KeywordAlert> existing) {
    final phrase = value?.trim().toLowerCase() ?? '';
    if (phrase.length < 3) return 'Use at least 3 characters';
    return existing.any((k) => k.phrase.toLowerCase() == phrase)
        ? 'You already have this alert'
        : null;
  }

  @override
  List<Object?> get props => [id, phrase, isEnabled];
}

enum AlertKind {
  breaking('Breaking news'),
  reporter('Reporters you follow'),
  keyword('Keyword alerts'),
  live('Live coverage'),
  reply('Replies to your comments');

  const AlertKind(this.label);

  final String label;
}

/// One entry of the alerts inbox, computed from news and comments.
class NewsAlert extends Equatable {
  const NewsAlert({
    required this.kind,
    required this.at,
    required this.title,
    required this.body,
    this.articleId,
    this.liveId,
  });

  final AlertKind kind;
  final DateTime at;
  final String title;
  final String body;
  final String? articleId;
  final String? liveId;

  @override
  List<Object?> get props => [kind, at, title, body, articleId, liveId];
}

/// Builds the inbox, newest first. An article raises at most one alert, for the
/// strongest reason. Articles older than [window] are ignored.
List<NewsAlert> buildAlerts({
  required List<Article> articles,
  required List<LiveStory> live,
  required List<Comment> comments,
  required List<KeywordAlert> keywords,
  required Interests interests,
  required Set<AlertKind> enabled,
  required String? userId,
  required DateTime now,
  Duration window = const Duration(days: 4),
}) {
  final alerts = <NewsAlert>[];
  for (final a in articles) {
    if (now.difference(a.publishedAt) > window || interests.isMuted(a)) {
      continue;
    }
    final phrase = keywords
        .where((k) => k.isEnabled && a.mentions(k.phrase))
        .firstOrNull
        ?.phrase;
    final (kind, title) = switch (a) {
      _ when a.isBreaking && enabled.contains(AlertKind.breaking) => (
        AlertKind.breaking,
        'Breaking news',
      ),
      _ when phrase != null && enabled.contains(AlertKind.keyword) => (
        AlertKind.keyword,
        'Mentions "$phrase"',
      ),
      _
          when interests.follows(FollowKind.reporter, a.author) &&
              enabled.contains(AlertKind.reporter) =>
        (AlertKind.reporter, 'New from ${a.author}'),
      _ => (null, ''),
    };
    if (kind == null) continue;
    alerts.add(
      NewsAlert(
        kind: kind,
        at: a.publishedAt,
        title: title,
        body: a.headline,
        articleId: a.id,
      ),
    );
  }
  if (enabled.contains(AlertKind.live)) {
    for (final story in live.where(
      (s) => interests.follows(FollowKind.live, s.id),
    )) {
      for (final u in story.timeline(keyOnly: true)) {
        alerts.add(
          NewsAlert(
            kind: AlertKind.live,
            at: u.at,
            title: story.title,
            body: u.title,
            liveId: story.id,
          ),
        );
      }
    }
  }
  if (enabled.contains(AlertKind.reply) && userId != null) {
    final mine = {
      for (final c in comments)
        if (c.isBy(userId)) c.id,
    };
    for (final c in comments) {
      if (!mine.contains(c.parentId) || c.isBy(userId)) continue;
      alerts.add(
        NewsAlert(
          kind: AlertKind.reply,
          at: c.at,
          title: '${c.author} replied to you',
          body: c.body,
          articleId: c.articleId,
        ),
      );
    }
  }
  return alerts..sort((a, b) => b.at.compareTo(a.at));
}
