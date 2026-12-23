import 'package:newswire/core/core.dart';

import '../domain/article.dart';
import '../domain/live_story.dart';
import '../domain/reporter.dart';

Article articleFromJson(Json json) => Article(
  id: json['id'] as String,
  headline: json['headline'] as String,
  summary: json['summary'] as String,
  keyPoints: (json['keyPoints'] as List<dynamic>? ?? const []).cast<String>(),
  paragraphs: (json['paragraphs'] as List<dynamic>).cast<String>(),
  author: json['author'] as String,
  place: json['place'] as String? ?? '',
  category: NewsCategory.values.byName(json['category'] as String),
  topics: (json['topics'] as List<dynamic>? ?? const []).cast<String>(),
  publishedAt: DateTime.parse(json['publishedAt'] as String),
  isBreaking: json['isBreaking'] as bool? ?? false,
  isSaved: json['isSaved'] as bool? ?? false,
);

Json articleToJson(Article a) => {
  'id': a.id,
  'headline': a.headline,
  'summary': a.summary,
  'keyPoints': a.keyPoints,
  'paragraphs': a.paragraphs,
  'author': a.author,
  'place': a.place,
  'category': a.category.name,
  'topics': a.topics,
  'publishedAt': a.publishedAt.toIso8601String(),
  'isBreaking': a.isBreaking,
  'isSaved': a.isSaved,
};

Reporter reporterFromJson(Json json) => Reporter(
  id: json['id'] as String,
  role: json['role'] as String,
  base: json['base'] as String,
  bio: json['bio'] as String,
);

Json reporterToJson(Reporter r) => {
  'id': r.id,
  'role': r.role,
  'base': r.base,
  'bio': r.bio,
};

LiveStory liveStoryFromJson(Json json) => LiveStory(
  id: json['id'] as String,
  title: json['title'] as String,
  summary: json['summary'] as String,
  category: NewsCategory.values.byName(json['category'] as String),
  isActive: json['isActive'] as bool,
  articleId: json['articleId'] as String?,
  updates: [
    for (final u in (json['updates'] as List<dynamic>).cast<Json>())
      LiveUpdate(
        at: DateTime.parse(u['at'] as String),
        title: u['title'] as String,
        body: u['body'] as String,
        isKey: u['isKey'] as bool? ?? false,
      ),
  ],
);

Json liveStoryToJson(LiveStory s) => {
  'id': s.id,
  'title': s.title,
  'summary': s.summary,
  'category': s.category.name,
  'isActive': s.isActive,
  'articleId': s.articleId,
  'updates': [
    for (final u in s.updates)
      {
        'at': u.at.toIso8601String(),
        'title': u.title,
        'body': u.body,
        'isKey': u.isKey,
      },
  ],
};
