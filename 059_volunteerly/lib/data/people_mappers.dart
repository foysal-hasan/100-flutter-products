import 'package:volunteerly/core/core.dart';

import '../domain/matching.dart';
import '../domain/opportunity.dart';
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

Crew crewFromJson(Json j) => Crew(
  id: j['id'] as String,
  name: j['name'] as String,
  motto: j['motto'] as String,
  memberIds: (j['memberIds'] as List<dynamic>).cast<String>(),
  monthlyGoal: (j['monthlyGoal'] as num).toInt(),
  joined: j['joined'] as bool? ?? false,
);

Json crewToJson(Crew c) => {
  'id': c.id,
  'name': c.name,
  'motto': c.motto,
  'memberIds': c.memberIds,
  'monthlyGoal': c.monthlyGoal,
  'joined': c.joined,
};

CrewUpdate updateFromJson(Json j) => CrewUpdate(
  id: j['id'] as String,
  memberId: j['memberId'] as String,
  title: j['title'] as String,
  cause: Cause.values.byName(j['cause'] as String),
  hours: (j['hours'] as num).toDouble(),
  at: DateTime.parse(j['at'] as String),
  message: j['message'] as String? ?? '',
  otherCheers: (j['cheers'] as num? ?? 0).toInt(),
  cheered: j['cheered'] as bool? ?? false,
);

Json updateToJson(CrewUpdate u) => {
  'id': u.id,
  'memberId': u.memberId,
  'title': u.title,
  'cause': u.cause.name,
  'hours': u.hours,
  'at': u.at.toIso8601String(),
  'message': u.message,
  'cheers': u.otherCheers,
  'cheered': u.cheered,
};

Signup signupFromJson(Json j) => Signup(
  id: j['id'] as String,
  opportunityId: j['opportunityId'] as String,
  shiftId: j['shiftId'] as String,
  memberId: j['memberId'] as String,
  attended: j['attended'] as bool?,
);

Json signupToJson(Signup s) => {
  'id': s.id,
  'opportunityId': s.opportunityId,
  'shiftId': s.shiftId,
  'memberId': s.memberId,
  'attended': s.attended,
};

VolunteerProfile profileFromJson(Json j) => VolunteerProfile(
  skills: {
    for (final s in (j['skills'] as List<dynamic>).cast<String>())
      Skill.values.byName(s),
  },
  causes: {
    for (final c in (j['causes'] as List<dynamic>).cast<String>())
      Cause.values.byName(c),
  },
  slots: {
    for (final s in (j['slots'] as List<dynamic>).cast<Json>())
      (
        weekday: (s['weekday'] as num).toInt(),
        part: DayPart.values.byName(s['part'] as String),
      ),
  },
  maxDistanceKm: (j['maxDistanceKm'] as num).toDouble(),
);

Json profileToJson(VolunteerProfile p) => {
  'id': p.id,
  'skills': [for (final s in p.skills) s.name],
  'causes': [for (final c in p.causes) c.name],
  'slots': [
    for (final s in p.slots) {'weekday': s.weekday, 'part': s.part.name},
  ],
  'maxDistanceKm': p.maxDistanceKm,
};
