import 'package:metricly/core/core.dart';

import '../domain/access.dart';
import '../domain/insight.dart';
import '../domain/library.dart';
import '../domain/metric.dart';
import '../domain/period.dart';
import '../domain/product.dart';
import '../domain/alert.dart';

DateTime _date(Object? value) => DateTime.parse(value! as String);

String _day(DateTime d) => Fmt.pattern('yyyy-MM-dd', d);

List<int> _ints(Object? value) => (value! as List<dynamic>).cast<int>();

DailyStat statFromJson(Json json) => DailyStat(
  id: json['id'] as String,
  date: _date(json['date']),
  channel: Channel.values.byName(json['channel'] as String),
  device: Device.values.byName(json['device'] as String),
  visitors: json['visitors'] as int,
  productViews: json['productViews'] as int,
  carts: json['carts'] as int,
  checkouts: json['checkouts'] as int,
  orders: json['orders'] as int,
  revenue: json['revenue'] as int,
  refunds: json['refunds'] as int,
  adSpend: json['adSpend'] as int,
  newCustomers: json['newCustomers'] as int,
);

Json statToJson(DailyStat s) => {
  'id': s.id,
  'date': _day(s.date),
  'channel': s.channel.name,
  'device': s.device.name,
  'visitors': s.visitors,
  'productViews': s.productViews,
  'carts': s.carts,
  'checkouts': s.checkouts,
  'orders': s.orders,
  'revenue': s.revenue,
  'refunds': s.refunds,
  'adSpend': s.adSpend,
  'newCustomers': s.newCustomers,
};

Product productFromJson(Json json) => Product(
  id: json['id'] as String,
  name: json['name'] as String,
  category: json['category'] as String,
  cents: json['cents'] as int,
  stock: json['stock'] as int,
  weeklyUnits: _ints(json['weeklyUnits']),
  weeklyViews: _ints(json['weeklyViews']),
);

Json productToJson(Product p) => {
  'id': p.id,
  'name': p.name,
  'category': p.category,
  'cents': p.cents,
  'stock': p.stock,
  'weeklyUnits': p.weeklyUnits,
  'weeklyViews': p.weeklyViews,
};

Cohort cohortFromJson(Json json) => Cohort(
  id: json['id'] as String,
  month: _date(json['month']),
  size: json['size'] as int,
  active: _ints(json['active']),
);

Json cohortToJson(Cohort c) => {
  'id': c.id,
  'month': _day(c.month),
  'size': c.size,
  'active': c.active,
};

Query _queryFromJson(Json json) => Query(
  metric: Metric.values.byName(json['metric'] as String),
  days: json['days'] as int,
  custom: json['from'] == null
      ? null
      : Period(_date(json['from']), _date(json['to'])),
  channel: Channel.values.asNameMap()[json['channel']],
  device: Device.values.asNameMap()[json['device']],
  byChannel: json['byChannel'] as bool,
  grain: Grain.values.byName(json['grain'] as String),
  compare: Compare.values.byName(json['compare'] as String),
);

Json _queryToJson(Query q) => {
  'metric': q.metric.name,
  'days': q.days,
  'from': q.custom == null ? null : _day(q.custom!.start),
  'to': q.custom == null ? null : _day(q.custom!.end),
  'channel': q.channel?.name,
  'device': q.device?.name,
  'byChannel': q.byChannel,
  'grain': q.grain.name,
  'compare': q.compare.name,
};

SavedReport reportFromJson(Json json) => SavedReport(
  id: json['id'] as String,
  name: json['name'] as String,
  query: _queryFromJson(json['query'] as Json),
  owner: json['owner'] as String,
  note: json['note'] as String,
  pinned: json['pinned'] as bool,
);

Json reportToJson(SavedReport r) => {
  'id': r.id,
  'name': r.name,
  'query': _queryToJson(r.query),
  'owner': r.owner,
  'note': r.note,
  'pinned': r.pinned,
};

Annotation annotationFromJson(Json json) => Annotation(
  id: json['id'] as String,
  date: _date(json['date']),
  text: json['text'] as String,
  author: json['author'] as String,
);

Json annotationToJson(Annotation a) => {
  'id': a.id,
  'date': _day(a.date),
  'text': a.text,
  'author': a.author,
};

Goal goalFromJson(Json json) => Goal(
  id: json['id'] as String,
  metric: Metric.values.byName(json['metric'] as String),
  target: (json['target'] as num).toDouble(),
  span: GoalSpan.values.byName(json['span'] as String),
  channel: Channel.values.asNameMap()[json['channel']],
);

Json goalToJson(Goal g) => {
  'id': g.id,
  'metric': g.metric.name,
  'target': g.target,
  'span': g.span.name,
  'channel': g.channel?.name,
};

AlertRule ruleFromJson(Json json) => AlertRule(
  id: json['id'] as String,
  metric: Metric.values.byName(json['metric'] as String),
  condition: Condition.values.byName(json['condition'] as String),
  threshold: (json['threshold'] as num).toDouble(),
  channel: Channel.values.asNameMap()[json['channel']],
  isOn: json['isOn'] as bool,
);

Json ruleToJson(AlertRule r) => {
  'id': r.id,
  'metric': r.metric.name,
  'condition': r.condition.name,
  'threshold': r.threshold,
  'channel': r.channel?.name,
  'isOn': r.isOn,
};

AuditEntry auditFromJson(Json json) => AuditEntry(
  id: json['id'] as String,
  at: _date(json['at']),
  actor: json['actor'] as String,
  text: json['text'] as String,
);

Json auditToJson(AuditEntry e) => {
  'id': e.id,
  'at': e.at.toIso8601String(),
  'actor': e.actor,
  'text': e.text,
};
