import 'package:timesheet_pro/core/core.dart';

import '../domain/expense.dart';
import '../domain/invoice.dart';
import '../domain/project.dart';
import '../domain/time_entry.dart';
import '../domain/week.dart';

CrudRepository<Client> clientRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/clients',
  fromJson: clientFromJson,
  toJson: (c) => {
    'id': c.id,
    'name': c.name,
    'contact': c.contact,
    'email': c.email,
    'address': c.address,
    'termsDays': c.termsDays,
  },
);

Client clientFromJson(Json json) => Client(
  id: json['id'] as String,
  name: json['name'] as String,
  contact: json['contact'] as String? ?? '',
  email: json['email'] as String? ?? '',
  address: json['address'] as String? ?? '',
  termsDays: json['termsDays'] as int? ?? 14,
);

CrudRepository<Project> projectRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/projects',
  fromJson: projectFromJson,
  toJson: (p) => {
    'id': p.id,
    'name': p.name,
    'clientId': p.clientId,
    'rateCents': p.rateCents,
    'color': p.color,
    'tasks': p.tasks,
    'budgetHours': p.budgetHours,
    'archived': p.archived,
  },
);

Project projectFromJson(Json json) => Project(
  id: json['id'] as String,
  name: json['name'] as String,
  clientId: json['clientId'] as String,
  rateCents: json['rateCents'] as int,
  color: json['color'] as int,
  tasks: (json['tasks'] as List<dynamic>? ?? const []).cast<String>(),
  budgetHours: json['budgetHours'] as int?,
  archived: json['archived'] as bool? ?? false,
);

CrudRepository<TimeEntry> entryRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/entries',
  fromJson: entryFromJson,
  toJson: entryToJson,
);

TimeEntry entryFromJson(Json json) => TimeEntry(
  id: json['id'] as String,
  projectId: json['projectId'] as String,
  start: DateTime.parse(json['start'] as String),
  duration: Duration(seconds: (json['seconds'] as num).toInt()),
  task: json['task'] as String? ?? '',
  note: json['note'] as String? ?? '',
  billable: json['billable'] as bool? ?? true,
  invoiceId: json['invoiceId'] as String? ?? '',
);

Json entryToJson(TimeEntry e) => {
  'id': e.id,
  'projectId': e.projectId,
  'start': e.start.toIso8601String(),
  'seconds': e.duration.inSeconds,
  'task': e.task,
  'note': e.note,
  'billable': e.billable,
  'invoiceId': e.invoiceId,
};

CrudRepository<Expense> expenseRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/expenses',
  fromJson: expenseFromJson,
  toJson: expenseToJson,
);

Expense expenseFromJson(Json json) => Expense(
  id: json['id'] as String,
  projectId: json['projectId'] as String,
  date: DateTime.parse(json['date'] as String),
  description: json['description'] as String,
  cents: json['cents'] as int,
  billable: json['billable'] as bool? ?? true,
  invoiceId: json['invoiceId'] as String? ?? '',
);

Json expenseToJson(Expense e) => {
  'id': e.id,
  'projectId': e.projectId,
  'date': e.date.toIso8601String(),
  'description': e.description,
  'cents': e.cents,
  'billable': e.billable,
  'invoiceId': e.invoiceId,
};

CrudRepository<Invoice> invoiceRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/invoices',
  fromJson: invoiceFromJson,
  toJson: invoiceToJson,
);

Invoice invoiceFromJson(Json json) => Invoice(
  id: json['id'] as String,
  number: json['number'] as int,
  clientId: json['clientId'] as String,
  issued: DateTime.parse(json['issued'] as String),
  due: DateTime.parse(json['due'] as String),
  lines: [
    for (final l in (json['lines'] as List<dynamic>).cast<Json>())
      InvoiceLine(
        label: l['label'] as String,
        seconds: l['seconds'] as int? ?? 0,
        rateCents: l['rateCents'] as int? ?? 0,
        cents: l['cents'] as int,
      ),
  ],
  taxPercent: (json['taxPercent'] as num? ?? 0).toDouble(),
  stage: InvoiceStage.values.asNameMap()[json['stage']] ?? InvoiceStage.draft,
  paidOn: json['paidOn'] == null
      ? null
      : DateTime.parse(json['paidOn'] as String),
  note: json['note'] as String? ?? '',
);

Json invoiceToJson(Invoice i) => {
  'id': i.id,
  'number': i.number,
  'clientId': i.clientId,
  'issued': i.issued.toIso8601String(),
  'due': i.due.toIso8601String(),
  'lines': [
    for (final l in i.lines)
      {
        'label': l.label,
        'seconds': l.seconds,
        'rateCents': l.rateCents,
        'cents': l.cents,
      },
  ],
  'taxPercent': i.taxPercent,
  'stage': i.stage.name,
  'paidOn': i.paidOn?.toIso8601String(),
  'note': i.note,
};

CrudRepository<WeekSubmission> submissionRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/submissions',
      fromJson: (json) => WeekSubmission(
        id: json['id'] as String,
        submittedAt: DateTime.parse(json['submittedAt'] as String),
      ),
      toJson: (s) => {
        'id': s.id,
        'submittedAt': s.submittedAt.toIso8601String(),
      },
    );
