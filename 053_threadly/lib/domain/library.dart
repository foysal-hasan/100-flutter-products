import 'package:threadly/core/core.dart';

/// Named group of writers with its own feed.
class Circle extends Entity {
  const Circle({
    required this.id,
    required this.name,
    this.about = '',
    this.memberIds = const [],
    this.isPinned = false,
  });

  static const maxPinned = 3;

  @override
  final String id;
  final String name;
  final String about;
  final List<String> memberIds;

  /// Shown as a tab on the home feed.
  final bool isPinned;

  Circle copyWith({
    String? name,
    String? about,
    List<String>? memberIds,
    bool? isPinned,
  }) => Circle(
    id: id,
    name: name ?? this.name,
    about: about ?? this.about,
    memberIds: memberIds ?? this.memberIds,
    isPinned: isPinned ?? this.isPinned,
  );

  Circle toggleMember(String writerId) => copyWith(
    memberIds: memberIds.contains(writerId)
        ? memberIds.where((id) => id != writerId).toList()
        : [...memberIds, writerId],
  );

  @override
  List<Object?> get props => [id, name, about, memberIds, isPinned];
}

/// Unfinished note or thread.
class Draft extends Entity {
  const Draft({
    required this.id,
    required this.parts,
    required this.savedAt,
    this.replyToId,
    this.quoteId,
  });

  @override
  final String id;
  final List<String> parts;
  final DateTime savedAt;
  final String? replyToId;
  final String? quoteId;

  @override
  List<Object?> get props => [id, parts, savedAt, replyToId, quoteId];
}
