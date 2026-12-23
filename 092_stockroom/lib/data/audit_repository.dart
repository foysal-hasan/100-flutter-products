import 'package:stockroom/core/core.dart';

import '../domain/audit.dart';

RestRepository<AuditEntry> auditRepository(ApiClient api) =>
    RestRepository<AuditEntry>(
      api: api,
      path: '/audit',
      fromJson: (j) => AuditEntry(
        id: j['id'] as String,
        area: j['area'] as String,
        actor: j['actor'] as String,
        summary: j['summary'] as String,
        at: DateTime.parse(j['at'] as String),
      ),
      toJson: (e) => {
        'id': e.id,
        'area': e.area,
        'actor': e.actor,
        'summary': e.summary,
        'at': e.at.toIso8601String(),
      },
    );
