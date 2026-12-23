import 'package:budgetbee/core/core.dart';

import '../domain/bill.dart';
import '../domain/envelope.dart';
import '../domain/spend.dart';

double _money(Object? value) => (value! as num).toDouble();

RestRepository<Envelope> envelopeRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/envelopes',
  fromJson: (json) => Envelope(
    id: json['id'] as String,
    name: json['name'] as String,
    icon: json['icon'] as String,
    color: json['color'] as int,
    limit: _money(json['limit']),
    group: EnvelopeGroup.values.byName(json['group'] as String),
    rollover: json['rollover'] as bool,
    archived: json['archived'] as bool,
    goal: (json['goal'] as num?)?.toDouble(),
    position: json['position'] as int,
  ),
  toJson: (e) => {
    'id': e.id,
    'name': e.name,
    'icon': e.icon,
    'color': e.color,
    'limit': e.limit,
    'group': e.group.name,
    'rollover': e.rollover,
    'archived': e.archived,
    'goal': e.goal,
    'position': e.position,
  },
);

RestRepository<Assignment> assignmentRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/assignments',
      fromJson: (json) => Assignment(
        envelopeId: json['envelopeId'] as String,
        month: DateTime.parse(json['month'] as String),
        amount: _money(json['amount']),
      ),
      toJson: (a) => {
        'id': a.id,
        'envelopeId': a.envelopeId,
        'month': a.month.toIso8601String(),
        'amount': a.amount,
      },
    );

RestRepository<Move> moveRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/moves',
  fromJson: (json) => Move(
    id: json['id'] as String,
    fromId: json['fromId'] as String,
    toId: json['toId'] as String,
    amount: _money(json['amount']),
    date: DateTime.parse(json['date'] as String),
  ),
  toJson: (m) => {
    'id': m.id,
    'fromId': m.fromId,
    'toId': m.toId,
    'amount': m.amount,
    'date': m.date.toIso8601String(),
  },
);

RestRepository<Income> incomeRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/incomes',
  fromJson: (json) => Income(
    id: json['id'] as String,
    source: json['source'] as String,
    amount: _money(json['amount']),
    date: DateTime.parse(json['date'] as String),
  ),
  toJson: (i) => {
    'id': i.id,
    'source': i.source,
    'amount': i.amount,
    'date': i.date.toIso8601String(),
  },
);

RestRepository<Spend> spendRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/spends',
  fromJson: (json) => Spend(
    id: json['id'] as String,
    payee: json['payee'] as String,
    date: DateTime.parse(json['date'] as String),
    splits: [
      for (final part in (json['splits'] as List<dynamic>).cast<Json>())
        SpendPart(part['envelopeId'] as String, _money(part['amount'])),
    ],
    memo: json['memo'] as String? ?? '',
    cleared: json['cleared'] as bool? ?? false,
    billId: json['billId'] as String?,
  ),
  toJson: (s) => {
    'id': s.id,
    'payee': s.payee,
    'date': s.date.toIso8601String(),
    'splits': [
      for (final part in s.splits)
        {'envelopeId': part.envelopeId, 'amount': part.amount},
    ],
    'memo': s.memo,
    'cleared': s.cleared,
    'billId': s.billId,
  },
);

RestRepository<Bill> billRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/bills',
  fromJson: (json) => Bill(
    id: json['id'] as String,
    name: json['name'] as String,
    envelopeId: json['envelopeId'] as String,
    amount: _money(json['amount']),
    cadence: Cadence.values.byName(json['cadence'] as String),
    nextDue: DateTime.parse(json['nextDue'] as String),
    anchorDay: json['anchorDay'] as int,
    paused: json['paused'] as bool,
  ),
  toJson: (b) => {
    'id': b.id,
    'name': b.name,
    'envelopeId': b.envelopeId,
    'amount': b.amount,
    'cadence': b.cadence.name,
    'nextDue': b.nextDue.toIso8601String(),
    'anchorDay': b.anchorDay,
    'paused': b.paused,
  },
);
