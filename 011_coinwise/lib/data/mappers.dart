import 'package:coinwise/core/core.dart';

import '../domain/budget.dart';
import '../domain/category.dart';
import '../domain/entry.dart';
import '../domain/recurring.dart';
import '../domain/wallet.dart';

double _double(Object? value) => (value as num?)?.toDouble() ?? 0;
DateTime _date(Object? value) => DateTime.parse(value! as String);

Entry entryFromJson(Json json) => Entry(
  id: json['id'] as String,
  title: json['title'] as String,
  amount: _double(json['amount']),
  categoryId: json['categoryId'] as String,
  walletId: json['walletId'] as String,
  date: _date(json['date']),
  isIncome: json['isIncome'] as bool? ?? false,
  note: json['note'] as String? ?? '',
  receipt: json['receipt'] as String? ?? '',
  ruleId: json['ruleId'] as String?,
);

Json entryToJson(Entry e) => {
  'id': e.id,
  'title': e.title,
  'amount': e.amount,
  'categoryId': e.categoryId,
  'walletId': e.walletId,
  'date': e.date.toIso8601String(),
  'isIncome': e.isIncome,
  'note': e.note,
  'receipt': e.receipt,
  'ruleId': e.ruleId,
};

Category categoryFromJson(Json json) => Category(
  id: json['id'] as String,
  name: json['name'] as String,
  icon: json['icon'] as String,
  color: json['color'] as int,
  isIncome: json['isIncome'] as bool? ?? false,
  isArchived: json['isArchived'] as bool? ?? false,
);

Json categoryToJson(Category c) => {
  'id': c.id,
  'name': c.name,
  'icon': c.icon,
  'color': c.color,
  'isIncome': c.isIncome,
  'isArchived': c.isArchived,
};

Wallet walletFromJson(Json json) => Wallet(
  id: json['id'] as String,
  name: json['name'] as String,
  type: WalletType.values.byName(json['type'] as String),
  openingBalance: _double(json['openingBalance']),
  creditLimit: _double(json['creditLimit']),
  isArchived: json['isArchived'] as bool? ?? false,
);

Json walletToJson(Wallet w) => {
  'id': w.id,
  'name': w.name,
  'type': w.type.name,
  'openingBalance': w.openingBalance,
  'creditLimit': w.creditLimit,
  'isArchived': w.isArchived,
};

Transfer transferFromJson(Json json) => Transfer(
  id: json['id'] as String,
  fromId: json['fromId'] as String,
  toId: json['toId'] as String,
  amount: _double(json['amount']),
  date: _date(json['date']),
  note: json['note'] as String? ?? '',
);

Json transferToJson(Transfer t) => {
  'id': t.id,
  'fromId': t.fromId,
  'toId': t.toId,
  'amount': t.amount,
  'date': t.date.toIso8601String(),
  'note': t.note,
};

Budget budgetFromJson(Json json) => Budget(
  id: json['id'] as String,
  categoryId: json['categoryId'] as String,
  limit: _double(json['limit']),
  alertAt: (json['alertAt'] as num?)?.toDouble() ?? 0.8,
  rollover: json['rollover'] as bool? ?? false,
);

Json budgetToJson(Budget b) => {
  'id': b.id,
  'categoryId': b.categoryId,
  'limit': b.limit,
  'alertAt': b.alertAt,
  'rollover': b.rollover,
};

RecurringRule ruleFromJson(Json json) => RecurringRule(
  id: json['id'] as String,
  title: json['title'] as String,
  amount: _double(json['amount']),
  categoryId: json['categoryId'] as String,
  walletId: json['walletId'] as String,
  frequency: Frequency.values.byName(json['frequency'] as String),
  anchor: _date(json['anchor']),
  nextDue: _date(json['nextDue']),
  isIncome: json['isIncome'] as bool? ?? false,
  autoPost: json['autoPost'] as bool? ?? false,
  isPaused: json['isPaused'] as bool? ?? false,
);

Json ruleToJson(RecurringRule r) => {
  'id': r.id,
  'title': r.title,
  'amount': r.amount,
  'categoryId': r.categoryId,
  'walletId': r.walletId,
  'frequency': r.frequency.name,
  'anchor': r.anchor.toIso8601String(),
  'nextDue': r.nextDue.toIso8601String(),
  'isIncome': r.isIncome,
  'autoPost': r.autoPost,
  'isPaused': r.isPaused,
};
