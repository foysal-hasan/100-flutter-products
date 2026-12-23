import 'package:pipeline_crm/core/core.dart';

import '../domain/activity.dart';
import '../domain/audit.dart';
import '../domain/company.dart';
import '../domain/contact.dart';
import '../domain/deal.dart';
import '../domain/team.dart';

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

RestRepository<Deal> dealRepository(ApiClient api) => RestRepository<Deal>(
  api: api,
  path: '/deals',
  fromJson: (j) => Deal(
    id: j['id'] as String,
    title: j['title'] as String,
    contactId: j['contactId'] as String,
    companyId: j['companyId'] as String,
    ownerId: j['ownerId'] as String,
    value: (j['value'] as num).toDouble(),
    stage: DealStage.values.byName(j['stage'] as String),
    closeDate: DateTime.parse(j['closeDate'] as String),
    createdAt: DateTime.parse(j['createdAt'] as String),
    lastTouch: DateTime.parse(j['lastTouch'] as String),
    source: LeadSource.values.byName(j['source'] as String),
    closedAt: _date(j['closedAt']),
    lossReason: LossReason.values.asNameMap()[j['lossReason']],
  ),
  toJson: (d) => {
    'id': d.id,
    'title': d.title,
    'contactId': d.contactId,
    'companyId': d.companyId,
    'ownerId': d.ownerId,
    'value': d.value,
    'stage': d.stage.name,
    'closeDate': d.closeDate.toIso8601String(),
    'createdAt': d.createdAt.toIso8601String(),
    'lastTouch': d.lastTouch.toIso8601String(),
    'source': d.source.name,
    'closedAt': d.closedAt?.toIso8601String(),
    'lossReason': d.lossReason?.name,
  },
);

RestRepository<Company> companyRepository(ApiClient api) =>
    RestRepository<Company>(
      api: api,
      path: '/companies',
      fromJson: (j) => Company(
        id: j['id'] as String,
        name: j['name'] as String,
        industry: j['industry'] as String,
        city: j['city'] as String,
        size: CompanySize.values.byName(j['size'] as String),
      ),
      toJson: (c) => {
        'id': c.id,
        'name': c.name,
        'industry': c.industry,
        'city': c.city,
        'size': c.size.name,
      },
    );

RestRepository<Contact> contactRepository(ApiClient api) =>
    RestRepository<Contact>(
      api: api,
      path: '/contacts',
      fromJson: (j) => Contact(
        id: j['id'] as String,
        name: j['name'] as String,
        companyId: j['companyId'] as String,
        role: j['role'] as String,
        email: j['email'] as String,
        phone: j['phone'] as String,
        isDecisionMaker: j['isDecisionMaker'] as bool? ?? false,
      ),
      toJson: (c) => {
        'id': c.id,
        'name': c.name,
        'companyId': c.companyId,
        'role': c.role,
        'email': c.email,
        'phone': c.phone,
        'isDecisionMaker': c.isDecisionMaker,
      },
    );

RestRepository<Activity> activityRepository(ApiClient api) =>
    RestRepository<Activity>(
      api: api,
      path: '/activities',
      fromJson: (j) => Activity(
        id: j['id'] as String,
        dealId: j['dealId'] as String,
        ownerId: j['ownerId'] as String,
        type: ActivityType.values.byName(j['type'] as String),
        subject: j['subject'] as String,
        due: DateTime.parse(j['due'] as String),
        completedAt: _date(j['completedAt']),
        outcome: j['outcome'] as String? ?? '',
      ),
      toJson: (a) => {
        'id': a.id,
        'dealId': a.dealId,
        'ownerId': a.ownerId,
        'type': a.type.name,
        'subject': a.subject,
        'due': a.due.toIso8601String(),
        'completedAt': a.completedAt?.toIso8601String(),
        'outcome': a.outcome,
      },
    );

RestRepository<Member> memberRepository(ApiClient api) =>
    RestRepository<Member>(
      api: api,
      path: '/members',
      fromJson: (j) => Member(
        id: j['id'] as String,
        name: j['name'] as String,
        target: (j['target'] as num).toDouble(),
      ),
      toJson: (m) => {'id': m.id, 'name': m.name, 'target': m.target},
    );

RestRepository<Note> noteRepository(ApiClient api) => RestRepository<Note>(
  api: api,
  path: '/notes',
  fromJson: (j) => Note(
    id: j['id'] as String,
    dealId: j['dealId'] as String,
    author: j['author'] as String,
    text: j['text'] as String,
    at: DateTime.parse(j['at'] as String),
  ),
  toJson: (n) => {
    'id': n.id,
    'dealId': n.dealId,
    'author': n.author,
    'text': n.text,
    'at': n.at.toIso8601String(),
  },
);

RestRepository<AuditEntry> auditRepository(ApiClient api) =>
    RestRepository<AuditEntry>(
      api: api,
      path: '/audit',
      fromJson: (j) => AuditEntry(
        id: j['id'] as String,
        kind: AuditKind.values.byName(j['kind'] as String),
        actor: j['actor'] as String,
        summary: j['summary'] as String,
        at: DateTime.parse(j['at'] as String),
        dealId: j['dealId'] as String?,
      ),
      toJson: (e) => {
        'id': e.id,
        'kind': e.kind.name,
        'actor': e.actor,
        'summary': e.summary,
        'at': e.at.toIso8601String(),
        'dealId': e.dealId,
      },
    );
