import 'package:meetcircle/core/core.dart';

import '../domain/safety.dart';

SafetyRecord safetyFromJson(Json json) => SafetyRecord(
  id: json['id'] as String,
  kind: SafetyKind.values.byName(json['kind'] as String),
  targetId: json['targetId'] as String,
  targetName: json['targetName'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  until: json['until'] == null ? null : DateTime.parse(json['until'] as String),
  reason: json['reason'] == null
      ? null
      : ReportReason.values.byName(json['reason'] as String),
  note: json['note'] as String? ?? '',
);

Json safetyToJson(SafetyRecord r) => {
  'id': r.id,
  'kind': r.kind.name,
  'targetId': r.targetId,
  'targetName': r.targetName,
  'createdAt': r.createdAt.toIso8601String(),
  'until': r.until?.toIso8601String(),
  'reason': r.reason?.name,
  'note': r.note,
};
