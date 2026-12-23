import 'package:volunteerly/core/core.dart';

import '../domain/commitment.dart';
import '../domain/opportunity.dart';

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

int _int(Object? value) => (value as num? ?? 0).toInt();
double _double(Object? value) => (value as num? ?? 0).toDouble();

Organisation organisationFromJson(Json j) => Organisation(
  id: j['id'] as String,
  name: j['name'] as String,
  about: j['about'] as String,
  cause: Cause.values.byName(j['cause'] as String),
  place: j['place'] as String,
  coordinator: j['coordinator'] as String,
  since: _int(j['since']),
  isVerified: j['verified'] as bool? ?? false,
  otherFollowers: _int(j['followers']),
  followed: j['followed'] as bool? ?? false,
);

Json organisationToJson(Organisation o) => {
  'id': o.id,
  'name': o.name,
  'about': o.about,
  'cause': o.cause.name,
  'place': o.place,
  'coordinator': o.coordinator,
  'since': o.since,
  'verified': o.isVerified,
  'followers': o.otherFollowers,
  'followed': o.followed,
};

Shift _shiftFromJson(Json j) => Shift(
  id: j['id'] as String,
  start: DateTime.parse(j['start'] as String),
  hours: _double(j['hours']),
  capacity: _int(j['capacity']),
  taken: _int(j['taken']),
  waiting: _int(j['waiting']),
);

Json _shiftToJson(Shift s) => {
  'id': s.id,
  'start': s.start.toIso8601String(),
  'hours': s.hours,
  'capacity': s.capacity,
  'taken': s.taken,
  'waiting': s.waiting,
};

Opportunity opportunityFromJson(Json j) => Opportunity(
  id: j['id'] as String,
  title: j['title'] as String,
  organisationId: j['organisationId'] as String?,
  hostId: j['hostId'] as String?,
  cause: Cause.values.byName(j['cause'] as String),
  about: j['about'] as String,
  place: j['place'] as String,
  distanceKm: _double(j['distanceKm']),
  minAge: _int(j['minAge']),
  skills: [
    for (final s in (j['skills'] as List<dynamic>? ?? []).cast<String>())
      Skill.values.byName(s),
  ],
  bring: (j['bring'] as List<dynamic>? ?? []).cast<String>(),
  impactUnit: j['impactUnit'] as String? ?? '',
  impactPerHour: _double(j['impactPerHour']),
  shifts: [
    for (final s in (j['shifts'] as List<dynamic>).cast<Json>())
      _shiftFromJson(s),
  ],
  saved: j['saved'] as bool? ?? false,
);

Json opportunityToJson(Opportunity o) => {
  'id': o.id,
  'title': o.title,
  'organisationId': o.organisationId,
  'hostId': o.hostId,
  'cause': o.cause.name,
  'about': o.about,
  'place': o.place,
  'distanceKm': o.distanceKm,
  'minAge': o.minAge,
  'skills': [for (final s in o.skills) s.name],
  'bring': o.bring,
  'impactUnit': o.impactUnit,
  'impactPerHour': o.impactPerHour,
  'shifts': [for (final s in o.shifts) _shiftToJson(s)],
  'saved': o.saved,
};

Commitment commitmentFromJson(Json j) => Commitment(
  id: j['id'] as String,
  opportunityId: j['opportunityId'] as String?,
  shiftId: j['shiftId'] as String?,
  title: j['title'] as String,
  group: j['group'] as String,
  cause: Cause.values.byName(j['cause'] as String),
  start: DateTime.parse(j['start'] as String),
  hours: _double(j['hours']),
  status: CommitmentStatus.values.byName(j['status'] as String),
  waitPosition: _int(j['waitPosition']),
  checkedInAt: _date(j['checkedInAt']),
  submittedAt: _date(j['submittedAt']),
  isLateCancel: j['lateCancel'] as bool? ?? false,
  impact: _double(j['impact']),
  impactUnit: j['impactUnit'] as String? ?? '',
  note: j['note'] as String? ?? '',
);

Json commitmentToJson(Commitment c) => {
  'id': c.id,
  'opportunityId': c.opportunityId,
  'shiftId': c.shiftId,
  'title': c.title,
  'group': c.group,
  'cause': c.cause.name,
  'start': c.start.toIso8601String(),
  'hours': c.hours,
  'status': c.status.name,
  'waitPosition': c.waitPosition,
  'checkedInAt': c.checkedInAt?.toIso8601String(),
  'submittedAt': c.submittedAt?.toIso8601String(),
  'lateCancel': c.isLateCancel,
  'impact': c.impact,
  'impactUnit': c.impactUnit,
  'note': c.note,
};
