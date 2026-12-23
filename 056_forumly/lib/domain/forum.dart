import 'package:forumly/core/core.dart';

/// Icons a community can pick.
enum CommunityIcon {
  palette(Icons.palette_rounded),
  code(Icons.code_rounded),
  games(Icons.sports_esports_rounded),
  science(Icons.science_rounded),
  music(Icons.headphones_rounded),
  cooking(Icons.ramen_dining_rounded),
  garden(Icons.local_florist_rounded),
  books(Icons.auto_stories_rounded),
  bike(Icons.directions_bike_rounded),
  camera(Icons.photo_camera_rounded),
  pets(Icons.pets_rounded),
  tools(Icons.handyman_rounded);

  const CommunityIcon(this.icon);

  final IconData icon;
}

/// What kind of conversation a thread starts.
enum Flair {
  discussion('Discussion', Icons.forum_rounded, Color(0xFF6D5BD0)),
  question('Question', Icons.help_rounded, Color(0xFF2563EB)),
  guide('Guide', Icons.menu_book_rounded, Color(0xFF0F8A6B)),
  show('Show and tell', Icons.auto_awesome_rounded, Color(0xFFC2410C));

  const Flair(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class Community extends Entity {
  const Community({
    required this.id,
    required this.name,
    required this.about,
    required this.icon,
    required this.color,
    required this.moderatorIds,
    required this.createdAt,
    this.rules = const [],
    this.otherMembers = 0,
    this.joined = false,
  });

  @override
  final String id;
  final String name;
  final String about;
  final CommunityIcon icon;
  final Color color;
  final List<String> rules;

  /// The first moderator is the owner.
  final List<String> moderatorIds;
  final DateTime createdAt;

  /// Members other than the signed-in user.
  final int otherMembers;
  final bool joined;

  int get memberCount => otherMembers + (joined ? 1 : 0);

  bool isModerator(String userId) => moderatorIds.contains(userId);

  /// An owner has to stay so the community always has a moderator.
  bool canLeave(String userId) => moderatorIds.firstOrNull != userId;

  Community copyWith({
    String? name,
    String? about,
    CommunityIcon? icon,
    Color? color,
    List<String>? rules,
    bool? joined,
  }) => Community(
    id: id,
    name: name ?? this.name,
    about: about ?? this.about,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    moderatorIds: moderatorIds,
    createdAt: createdAt,
    rules: rules ?? this.rules,
    otherMembers: otherMembers,
    joined: joined ?? this.joined,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    about,
    icon,
    color,
    rules,
    moderatorIds,
    createdAt,
    otherMembers,
    joined,
  ];
}

class ForumThread extends Entity {
  const ForumThread({
    required this.id,
    required this.communityId,
    required this.title,
    required this.body,
    required this.authorId,
    required this.createdAt,
    this.flair = Flair.discussion,
    this.baseScore = 0,
    this.vote = 0,
    this.saved = false,
    this.pinned = false,
    this.locked = false,
    this.removed = false,
    this.editedAt,
    this.answerId,
  });

  @override
  final String id;
  final String communityId;
  final String title;
  final String body;
  final String authorId;
  final DateTime createdAt;
  final Flair flair;

  /// Votes from everyone except the signed-in user.
  final int baseScore;
  final int vote;
  final bool saved;
  final bool pinned;
  final bool locked;

  /// Taken down by a moderator.
  final bool removed;
  final DateTime? editedAt;

  /// Reply the author accepted, for questions.
  final String? answerId;

  int get score => baseScore + vote;

  ForumThread copyWith({
    String? communityId,
    String? title,
    String? body,
    Flair? flair,
    int? vote,
    bool? saved,
    bool? pinned,
    bool? locked,
    bool? removed,
    DateTime? editedAt,
    String? Function()? answerId,
  }) => ForumThread(
    id: id,
    communityId: communityId ?? this.communityId,
    title: title ?? this.title,
    body: body ?? this.body,
    authorId: authorId,
    createdAt: createdAt,
    flair: flair ?? this.flair,
    baseScore: baseScore,
    vote: vote ?? this.vote,
    saved: saved ?? this.saved,
    pinned: pinned ?? this.pinned,
    locked: locked ?? this.locked,
    removed: removed ?? this.removed,
    editedAt: editedAt ?? this.editedAt,
    answerId: answerId == null ? this.answerId : answerId(),
  );

  @override
  List<Object?> get props => [
    id,
    communityId,
    title,
    body,
    authorId,
    createdAt,
    flair,
    baseScore,
    vote,
    saved,
    pinned,
    locked,
    removed,
    editedAt,
    answerId,
  ];
}

class Reply extends Entity {
  const Reply({
    required this.id,
    required this.threadId,
    required this.authorId,
    required this.body,
    required this.createdAt,
    this.parentId,
    this.baseScore = 0,
    this.vote = 0,
    this.deleted = false,
    this.removed = false,
    this.editedAt,
  });

  @override
  final String id;
  final String threadId;
  final String? parentId;
  final String authorId;
  final String body;
  final DateTime createdAt;
  final int baseScore;
  final int vote;

  /// Deleted by its author but kept because others replied to it.
  final bool deleted;
  final bool removed;
  final DateTime? editedAt;

  int get score => baseScore + vote;

  bool get isGone => deleted || removed;

  Reply copyWith({
    String? body,
    int? vote,
    bool? deleted,
    bool? removed,
    DateTime? editedAt,
  }) => Reply(
    id: id,
    threadId: threadId,
    parentId: parentId,
    authorId: authorId,
    body: body ?? this.body,
    createdAt: createdAt,
    baseScore: baseScore,
    vote: vote ?? this.vote,
    deleted: deleted ?? this.deleted,
    removed: removed ?? this.removed,
    editedAt: editedAt ?? this.editedAt,
  );

  @override
  List<Object?> get props => [
    id,
    threadId,
    parentId,
    authorId,
    body,
    createdAt,
    baseScore,
    vote,
    deleted,
    removed,
    editedAt,
  ];
}

/// Unpublished thread, kept until it is posted or discarded.
class Draft extends Entity {
  const Draft({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
    this.communityId,
    this.flair = Flair.discussion,
  });

  @override
  final String id;
  final String title;
  final String body;
  final String? communityId;
  final Flair flair;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [id, title, body, communityId, flair, updatedAt];
}
