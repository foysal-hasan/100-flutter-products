import 'package:newswire/core/core.dart';

import 'article.dart';

class LiveUpdate extends Equatable {
  const LiveUpdate({
    required this.at,
    required this.title,
    required this.body,
    this.isKey = false,
  });

  final DateTime at;
  final String title;
  final String body;

  /// Marks the moments worth reading for someone arriving late.
  final bool isKey;

  @override
  List<Object?> get props => [at, title, body, isKey];
}

/// Rolling coverage of one event.
class LiveStory extends Entity {
  const LiveStory({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.isActive,
    required this.updates,
    this.articleId,
  });

  @override
  final String id;
  final String title;
  final String summary;
  final NewsCategory category;
  final bool isActive;
  final List<LiveUpdate> updates;

  /// The main report about this event.
  final String? articleId;

  /// Newest first, optionally only the key moments.
  List<LiveUpdate> timeline({bool keyOnly = false}) =>
      updates.where((u) => !keyOnly || u.isKey).toList()
        ..sort((a, b) => b.at.compareTo(a.at));

  @override
  List<Object?> get props => [
    id,
    title,
    summary,
    category,
    isActive,
    updates,
    articleId,
  ];
}
