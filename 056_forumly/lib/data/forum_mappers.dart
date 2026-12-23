import 'package:forumly/core/core.dart';

import '../domain/forum.dart';
import '../domain/moderation.dart';
import '../domain/people.dart';

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

Community communityFromJson(Json j) => Community(
  id: j['id'] as String,
  name: j['name'] as String,
  about: j['about'] as String,
  icon: CommunityIcon.values.byName(j['icon'] as String),
  color: Color((j['color'] as num).toInt()),
  rules: (j['rules'] as List<dynamic>).cast<String>(),
  moderatorIds: (j['moderatorIds'] as List<dynamic>).cast<String>(),
  createdAt: DateTime.parse(j['createdAt'] as String),
  otherMembers: (j['otherMembers'] as num).toInt(),
  joined: j['joined'] as bool? ?? false,
);

Json communityToJson(Community c) => {
  'id': c.id,
  'name': c.name,
  'about': c.about,
  'icon': c.icon.name,
  'color': c.color.toARGB32(),
  'rules': c.rules,
  'moderatorIds': c.moderatorIds,
  'createdAt': c.createdAt.toIso8601String(),
  'otherMembers': c.otherMembers,
  'joined': c.joined,
};

ForumThread threadFromJson(Json j) => ForumThread(
  id: j['id'] as String,
  communityId: j['communityId'] as String,
  title: j['title'] as String,
  body: j['body'] as String,
  authorId: j['authorId'] as String,
  createdAt: DateTime.parse(j['createdAt'] as String),
  flair: Flair.values.byName(j['flair'] as String? ?? 'discussion'),
  baseScore: (j['score'] as num).toInt(),
  vote: (j['vote'] as num? ?? 0).toInt(),
  saved: j['saved'] as bool? ?? false,
  pinned: j['pinned'] as bool? ?? false,
  locked: j['locked'] as bool? ?? false,
  removed: j['removed'] as bool? ?? false,
  editedAt: _date(j['editedAt']),
  answerId: j['answerId'] as String?,
);

Json threadToJson(ForumThread t) => {
  'id': t.id,
  'communityId': t.communityId,
  'title': t.title,
  'body': t.body,
  'authorId': t.authorId,
  'createdAt': t.createdAt.toIso8601String(),
  'flair': t.flair.name,
  'score': t.baseScore,
  'vote': t.vote,
  'saved': t.saved,
  'pinned': t.pinned,
  'locked': t.locked,
  'removed': t.removed,
  'editedAt': t.editedAt?.toIso8601String(),
  'answerId': t.answerId,
};

Reply replyFromJson(Json j) => Reply(
  id: j['id'] as String,
  threadId: j['threadId'] as String,
  parentId: j['parentId'] as String?,
  authorId: j['authorId'] as String,
  body: j['body'] as String,
  createdAt: DateTime.parse(j['createdAt'] as String),
  baseScore: (j['score'] as num).toInt(),
  vote: (j['vote'] as num? ?? 0).toInt(),
  deleted: j['deleted'] as bool? ?? false,
  removed: j['removed'] as bool? ?? false,
  editedAt: _date(j['editedAt']),
);

Json replyToJson(Reply r) => {
  'id': r.id,
  'threadId': r.threadId,
  'parentId': r.parentId,
  'authorId': r.authorId,
  'body': r.body,
  'createdAt': r.createdAt.toIso8601String(),
  'score': r.baseScore,
  'vote': r.vote,
  'deleted': r.deleted,
  'removed': r.removed,
  'editedAt': r.editedAt?.toIso8601String(),
};

Draft draftFromJson(Json j) => Draft(
  id: j['id'] as String,
  title: j['title'] as String,
  body: j['body'] as String,
  communityId: j['communityId'] as String?,
  flair: Flair.values.byName(j['flair'] as String? ?? 'discussion'),
  updatedAt: DateTime.parse(j['updatedAt'] as String),
);

Json draftToJson(Draft d) => {
  'id': d.id,
  'title': d.title,
  'body': d.body,
  'communityId': d.communityId,
  'flair': d.flair.name,
  'updatedAt': d.updatedAt.toIso8601String(),
};

Member memberFromJson(Json j) => Member(
  id: j['id'] as String,
  name: j['name'] as String,
  handle: j['handle'] as String,
  bio: j['bio'] as String,
  joinedAt: DateTime.parse(j['joinedAt'] as String),
);

Json memberToJson(Member m) => {
  'id': m.id,
  'name': m.name,
  'handle': m.handle,
  'bio': m.bio,
  'joinedAt': m.joinedAt.toIso8601String(),
};

Bond bondFromJson(Json j) => Bond(
  memberId: j['memberId'] as String,
  kind: BondKind.values.byName(j['kind'] as String),
  since: DateTime.parse(j['since'] as String),
);

Json bondToJson(Bond b) => {
  'id': b.id,
  'memberId': b.memberId,
  'kind': b.kind.name,
  'since': b.since.toIso8601String(),
};

Report reportFromJson(Json j) => Report(
  id: j['id'] as String,
  target: ReportTarget.values.byName(j['target'] as String),
  targetId: j['targetId'] as String,
  communityId: j['communityId'] as String?,
  reporterId: j['reporterId'] as String,
  reason: ReportReason.values.byName(j['reason'] as String),
  note: j['note'] as String? ?? '',
  createdAt: DateTime.parse(j['createdAt'] as String),
  status: ReportStatus.values.byName(j['status'] as String? ?? 'open'),
  resolvedAt: _date(j['resolvedAt']),
);

Json reportToJson(Report r) => {
  'id': r.id,
  'target': r.target.name,
  'targetId': r.targetId,
  'communityId': r.communityId,
  'reporterId': r.reporterId,
  'reason': r.reason.name,
  'note': r.note,
  'createdAt': r.createdAt.toIso8601String(),
  'status': r.status.name,
  'resolvedAt': r.resolvedAt?.toIso8601String(),
};
