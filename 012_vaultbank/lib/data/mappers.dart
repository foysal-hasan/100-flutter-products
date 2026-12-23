import 'package:vaultbank/core/core.dart';

import '../domain/account.dart';
import '../domain/bank_card.dart';
import '../domain/payment.dart';
import '../domain/schedule.dart';
import '../domain/transaction.dart';

double _double(Object? value) => (value! as num).toDouble();
DateTime _date(Object? value) => DateTime.parse(value! as String);
DateTime? _dateOrNull(Object? value) => value == null ? null : _date(value);

Account accountFromJson(Json json) => Account(
  id: json['id'] as String,
  name: json['name'] as String,
  number: json['number'] as String,
  balance: _double(json['balance']),
);

Json accountToJson(Account a) => {
  'id': a.id,
  'name': a.name,
  'number': a.number,
  'balance': a.balance,
};

Vault vaultFromJson(Json json) => Vault(
  id: json['id'] as String,
  name: json['name'] as String,
  icon: json['icon'] as String,
  saved: _double(json['saved']),
  target: _double(json['target']),
  deadline: _dateOrNull(json['deadline']),
  roundUpsFrom: _dateOrNull(json['roundUpsFrom']),
);

Json vaultToJson(Vault v) => {
  'id': v.id,
  'name': v.name,
  'icon': v.icon,
  'saved': v.saved,
  'target': v.target,
  'deadline': v.deadline?.toIso8601String(),
  'roundUpsFrom': v.roundUpsFrom?.toIso8601String(),
};

BankCard cardFromJson(Json json) => BankCard(
  id: json['id'] as String,
  label: json['label'] as String,
  number: json['number'] as String,
  expiry: _date(json['expiry']),
  accountId: json['accountId'] as String,
  monthlyLimit: _double(json['monthlyLimit']),
  color: json['color'] as int,
  isVirtual: json['isVirtual'] as bool? ?? false,
  isFrozen: json['isFrozen'] as bool? ?? false,
  isCancelled: json['isCancelled'] as bool? ?? false,
  allowsOnline: json['allowsOnline'] as bool? ?? true,
  allowsContactless: json['allowsContactless'] as bool? ?? true,
  allowsCash: json['allowsCash'] as bool? ?? true,
);

Json cardToJson(BankCard c) => {
  'id': c.id,
  'label': c.label,
  'number': c.number,
  'expiry': c.expiry.toIso8601String(),
  'accountId': c.accountId,
  'monthlyLimit': c.monthlyLimit,
  'color': c.color,
  'isVirtual': c.isVirtual,
  'isFrozen': c.isFrozen,
  'isCancelled': c.isCancelled,
  'allowsOnline': c.allowsOnline,
  'allowsContactless': c.allowsContactless,
  'allowsCash': c.allowsCash,
};

BankTransaction transactionFromJson(Json json) => BankTransaction(
  id: json['id'] as String,
  accountId: json['accountId'] as String,
  title: json['title'] as String,
  category: json['category'] as String,
  amount: _double(json['amount']),
  date: _date(json['date']),
  note: json['note'] as String? ?? '',
  cardId: json['cardId'] as String?,
  payeeId: json['payeeId'] as String?,
  vaultId: json['vaultId'] as String?,
);

Json transactionToJson(BankTransaction t) => {
  'id': t.id,
  'accountId': t.accountId,
  'title': t.title,
  'category': t.category,
  'amount': t.amount,
  'date': t.date.toIso8601String(),
  'note': t.note,
  'cardId': t.cardId,
  'payeeId': t.payeeId,
  'vaultId': t.vaultId,
};

Dispute disputeFromJson(Json json) => Dispute(
  id: json['id'] as String,
  transactionId: json['transactionId'] as String,
  reason: DisputeReason.values.byName(json['reason'] as String),
  openedAt: _date(json['openedAt']),
  details: json['details'] as String? ?? '',
  isClosed: json['isClosed'] as bool? ?? false,
);

Json disputeToJson(Dispute d) => {
  'id': d.id,
  'transactionId': d.transactionId,
  'reason': d.reason.name,
  'openedAt': d.openedAt.toIso8601String(),
  'details': d.details,
  'isClosed': d.isClosed,
};

Payee payeeFromJson(Json json) => Payee(
  id: json['id'] as String,
  name: json['name'] as String,
  bank: json['bank'] as String,
  number: json['number'] as String,
  addedAt: _date(json['addedAt']),
  isFavourite: json['isFavourite'] as bool? ?? false,
);

Json payeeToJson(Payee p) => {
  'id': p.id,
  'name': p.name,
  'bank': p.bank,
  'number': p.number,
  'addedAt': p.addedAt.toIso8601String(),
  'isFavourite': p.isFavourite,
};

ScheduledPayment scheduledFromJson(Json json) => ScheduledPayment(
  id: json['id'] as String,
  payeeId: json['payeeId'] as String,
  accountId: json['accountId'] as String,
  amount: _double(json['amount']),
  frequency: PaymentFrequency.values.byName(json['frequency'] as String),
  day: json['day'] as int,
  nextDate: _date(json['nextDate']),
  note: json['note'] as String? ?? '',
  failedOn: _dateOrNull(json['failedOn']),
  isPaused: json['isPaused'] as bool? ?? false,
);

Json scheduledToJson(ScheduledPayment s) => {
  'id': s.id,
  'payeeId': s.payeeId,
  'accountId': s.accountId,
  'amount': s.amount,
  'frequency': s.frequency.name,
  'day': s.day,
  'nextDate': s.nextDate.toIso8601String(),
  'note': s.note,
  'failedOn': s.failedOn?.toIso8601String(),
  'isPaused': s.isPaused,
};
