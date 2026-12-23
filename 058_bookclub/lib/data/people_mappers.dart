import 'package:bookclub/core/core.dart';

import '../domain/people.dart';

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
  reason: ReportReason.values.byName(j['reason'] as String),
  note: j['note'] as String? ?? '',
  createdAt: DateTime.parse(j['createdAt'] as String),
);

Json reportToJson(Report r) => {
  'id': r.id,
  'target': r.target.name,
  'targetId': r.targetId,
  'reason': r.reason.name,
  'note': r.note,
  'createdAt': r.createdAt.toIso8601String(),
};
