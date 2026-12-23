import 'package:threadly/core/core.dart';

import '../domain/ballot.dart';
import '../domain/library.dart';
import '../domain/note.dart';
import '../domain/writer.dart';

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

List<Json> _list(Object? value) =>
    (value as List<dynamic>? ?? const []).cast<Json>();

List<String> _strings(Object? value) =>
    (value as List<dynamic>? ?? const []).cast<String>();

List<Mark> _marks(Object? value) => [
  for (final m in _list(value))
    Mark(by: m['by'] as String, at: DateTime.parse(m['at'] as String)),
];

List<Json> _marksToJson(List<Mark> marks) => [
  for (final m in marks) {'by': m.by, 'at': m.at.toIso8601String()},
];

Writer writerFromJson(Json json) => Writer(
  id: json['id'] as String,
  name: json['name'] as String,
  handle: json['handle'] as String,
  bio: json['bio'] as String? ?? '',
  link: json['link'] as String? ?? '',
  isFollowed: json['isFollowed'] as bool? ?? false,
  followsMeSince: _date(json['followsMeSince']),
  followers: json['followers'] as int? ?? 0,
  joinedAt: _date(json['joinedAt']),
);

Json writerToJson(Writer w) => {
  'id': w.id,
  'name': w.name,
  'handle': w.handle,
  'bio': w.bio,
  'link': w.link,
  'isFollowed': w.isFollowed,
  'followsMeSince': w.followsMeSince?.toIso8601String(),
  'followers': w.followers,
  'joinedAt': w.joinedAt?.toIso8601String(),
};

Ballot _ballotFromJson(Json json) => Ballot(
  options: [
    for (final o in _list(json['options']))
      BallotOption(o['label'] as String, o['votes'] as int? ?? 0),
  ],
  closesAt: DateTime.parse(json['closesAt'] as String),
  myVote: json['myVote'] as int?,
);

Note noteFromJson(Json json) => Note(
  id: json['id'] as String,
  authorId: json['authorId'] as String,
  body: json['body'] as String,
  postedAt: DateTime.parse(json['postedAt'] as String),
  parentId: json['parentId'] as String?,
  quoteId: json['quoteId'] as String?,
  ballot: json['ballot'] == null
      ? null
      : _ballotFromJson(json['ballot'] as Json),
  warning: json['warning'] as String? ?? '',
  replyRule: ReplyRule.values.byName(
    json['replyRule'] as String? ?? 'everyone',
  ),
  likes: json['likes'] as int? ?? 0,
  reposts: json['reposts'] as int? ?? 0,
  isLiked: json['isLiked'] as bool? ?? false,
  isReposted: json['isReposted'] as bool? ?? false,
  isBookmarked: json['isBookmarked'] as bool? ?? false,
  isPinned: json['isPinned'] as bool? ?? false,
  isHidden: json['isHidden'] as bool? ?? false,
  recentLikes: _marks(json['recentLikes']),
  recentReposts: _marks(json['recentReposts']),
  revisions: [
    for (final r in _list(json['revisions']))
      Revision(
        body: r['body'] as String,
        at: DateTime.parse(r['at'] as String),
      ),
  ],
);

Json noteToJson(Note n) => {
  'id': n.id,
  'authorId': n.authorId,
  'body': n.body,
  'postedAt': n.postedAt.toIso8601String(),
  'parentId': n.parentId,
  'quoteId': n.quoteId,
  'ballot': switch (n.ballot) {
    null => null,
    final b => {
      'options': [
        for (final o in b.options) {'label': o.label, 'votes': o.votes},
      ],
      'closesAt': b.closesAt.toIso8601String(),
      'myVote': b.myVote,
    },
  },
  'warning': n.warning,
  'replyRule': n.replyRule.name,
  'likes': n.likes,
  'reposts': n.reposts,
  'isLiked': n.isLiked,
  'isReposted': n.isReposted,
  'isBookmarked': n.isBookmarked,
  'isPinned': n.isPinned,
  'isHidden': n.isHidden,
  'recentLikes': _marksToJson(n.recentLikes),
  'recentReposts': _marksToJson(n.recentReposts),
  'revisions': [
    for (final r in n.revisions) {'body': r.body, 'at': r.at.toIso8601String()},
  ],
};

Circle circleFromJson(Json json) => Circle(
  id: json['id'] as String,
  name: json['name'] as String,
  about: json['about'] as String? ?? '',
  memberIds: _strings(json['memberIds']),
  isPinned: json['isPinned'] as bool? ?? false,
);

Json circleToJson(Circle c) => {
  'id': c.id,
  'name': c.name,
  'about': c.about,
  'memberIds': c.memberIds,
  'isPinned': c.isPinned,
};

Draft draftFromJson(Json json) => Draft(
  id: json['id'] as String,
  parts: _strings(json['parts']),
  savedAt: DateTime.parse(json['savedAt'] as String),
  replyToId: json['replyToId'] as String?,
  quoteId: json['quoteId'] as String?,
);

Json draftToJson(Draft d) => {
  'id': d.id,
  'parts': d.parts,
  'savedAt': d.savedAt.toIso8601String(),
  'replyToId': d.replyToId,
  'quoteId': d.quoteId,
};
