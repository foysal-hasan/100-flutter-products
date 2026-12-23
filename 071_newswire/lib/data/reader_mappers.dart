import 'package:newswire/core/core.dart';

import '../domain/alerts.dart';
import '../domain/comment.dart';
import '../domain/follow.dart';
import '../domain/library.dart';
import '../domain/reading.dart';

Follow followFromJson(Json json) => Follow(
  FollowKind.values.byName(json['kind'] as String),
  json['key'] as String,
);

Json followToJson(Follow f) => {'id': f.id, 'kind': f.kind.name, 'key': f.key};

Reading readingFromJson(Json json) => Reading(
  id: json['id'] as String,
  articleId: json['articleId'] as String,
  at: DateTime.parse(json['at'] as String),
  progress: (json['progress'] as num).toDouble(),
);

Json readingToJson(Reading r) => {
  'id': r.id,
  'articleId': r.articleId,
  'at': r.at.toIso8601String(),
  'progress': r.progress,
};

ReadingList readingListFromJson(Json json) => ReadingList(
  id: json['id'] as String,
  name: json['name'] as String,
  articleIds: (json['articleIds'] as List<dynamic>).cast<String>(),
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Json readingListToJson(ReadingList l) => {
  'id': l.id,
  'name': l.name,
  'articleIds': l.articleIds,
  'createdAt': l.createdAt.toIso8601String(),
};

Highlight highlightFromJson(Json json) => Highlight(
  id: json['id'] as String,
  articleId: json['articleId'] as String,
  paragraph: json['paragraph'] as int,
  color: HighlightColor.values.byName(json['color'] as String),
  note: json['note'] as String? ?? '',
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Json highlightToJson(Highlight h) => {
  'id': h.id,
  'articleId': h.articleId,
  'paragraph': h.paragraph,
  'color': h.color.name,
  'note': h.note,
  'createdAt': h.createdAt.toIso8601String(),
};

Comment commentFromJson(Json json) => Comment(
  id: json['id'] as String,
  articleId: json['articleId'] as String,
  authorId: json['authorId'] as String,
  author: json['author'] as String,
  at: DateTime.parse(json['at'] as String),
  body: json['body'] as String,
  likes: json['likes'] as int? ?? 0,
  likedByMe: json['likedByMe'] as bool? ?? false,
  parentId: json['parentId'] as String?,
);

Json commentToJson(Comment c) => {
  'id': c.id,
  'articleId': c.articleId,
  'authorId': c.authorId,
  'author': c.author,
  'at': c.at.toIso8601String(),
  'body': c.body,
  'likes': c.likes,
  'likedByMe': c.likedByMe,
  'parentId': c.parentId,
};

KeywordAlert keywordFromJson(Json json) => KeywordAlert(
  id: json['id'] as String,
  phrase: json['phrase'] as String,
  isEnabled: json['isEnabled'] as bool? ?? true,
);

Json keywordToJson(KeywordAlert k) => {
  'id': k.id,
  'phrase': k.phrase,
  'isEnabled': k.isEnabled,
};
