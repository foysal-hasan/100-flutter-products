import 'package:goalpot/core/core.dart';

import '../domain/goal.dart';
import '../domain/rule.dart';

double _number(Object? value) => (value! as num).toDouble();

DateTime? _dateOrNull(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

RestRepository<Goal> goalRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/goals',
  fromJson: (json) => Goal(
    id: json['id'] as String,
    name: json['name'] as String,
    icon: json['icon'] as String,
    color: json['color'] as int,
    target: _number(json['target']),
    created: DateTime.parse(json['created'] as String),
    deadline: DateTime.parse(json['deadline'] as String),
    note: json['note'] as String? ?? '',
    costs: [
      for (final c
          in (json['costs'] as List<dynamic>? ?? const <dynamic>[])
              .cast<Json>())
        CostItem(
          c['name'] as String,
          _number(c['amount']),
          paid: c['paid'] as bool,
        ),
    ],
    members: [
      ...(json['members'] as List<dynamic>? ?? const <dynamic>[])
          .cast<String>(),
    ],
    locked: json['locked'] as bool? ?? false,
    priority: json['priority'] as int? ?? 0,
    finishedOn: _dateOrNull(json['finishedOn']),
  ),
  toJson: (g) => {
    'id': g.id,
    'name': g.name,
    'icon': g.icon,
    'color': g.color,
    'target': g.target,
    'created': g.created.toIso8601String(),
    'deadline': g.deadline.toIso8601String(),
    'note': g.note,
    'costs': [
      for (final c in g.costs)
        {'name': c.name, 'amount': c.amount, 'paid': c.paid},
    ],
    'members': g.members,
    'locked': g.locked,
    'priority': g.priority,
    'finishedOn': g.finishedOn?.toIso8601String(),
  },
);

RestRepository<Entry> entryRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/entries',
  fromJson: (json) => Entry(
    id: json['id'] as String,
    goalId: json['goalId'] as String,
    amount: _number(json['amount']),
    date: DateTime.parse(json['date'] as String),
    source: EntrySource.values.byName(json['source'] as String? ?? 'manual'),
    note: json['note'] as String? ?? '',
    by: json['by'] as String? ?? '',
    moveId: json['moveId'] as String?,
  ),
  toJson: (e) => {
    'id': e.id,
    'goalId': e.goalId,
    'amount': e.amount,
    'date': e.date.toIso8601String(),
    'source': e.source.name,
    'note': e.note,
    'by': e.by,
    'moveId': e.moveId,
  },
);

RestRepository<SaveRule> ruleRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/rules',
  fromJson: (json) => SaveRule(
    id: json['id'] as String,
    goalId: json['goalId'] as String,
    kind: RuleKind.values.byName(json['kind'] as String),
    amount: _number(json['amount']),
    label: json['label'] as String? ?? '',
    cadence: Cadence.values.byName(json['cadence'] as String),
    nextOn: _dateOrNull(json['nextOn']),
    anchorDay: json['anchorDay'] as int,
    step: _number(json['step']),
    multiplier: json['multiplier'] as int,
    paused: json['paused'] as bool,
  ),
  toJson: (r) => {
    'id': r.id,
    'goalId': r.goalId,
    'kind': r.kind.name,
    'amount': r.amount,
    'label': r.label,
    'cadence': r.cadence.name,
    'nextOn': r.nextOn?.toIso8601String(),
    'anchorDay': r.anchorDay,
    'step': r.step,
    'multiplier': r.multiplier,
    'paused': r.paused,
  },
);
