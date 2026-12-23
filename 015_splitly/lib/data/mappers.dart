import 'package:splitly/core/core.dart';

import '../domain/group.dart';
import '../domain/money.dart';
import '../domain/people.dart';
import '../domain/split.dart';

DateTime _date(Object? value) => DateTime.parse(value! as String);
Map<String, int> _cents(Object? value) => {
  for (final MapEntry(:key, :value) in (value! as Json).entries)
    key: (value as num).toInt(),
};

SplitDraft _splitFromJson(Json json) => SplitDraft(
  mode: SplitMode.values.byName(json['mode'] as String? ?? 'equal'),
  values: (json['values'] as Json? ?? const {}).cast<String, num>(),
  items: [
    for (final item
        in (json['items'] as List<dynamic>? ?? const []).cast<Json>())
      ReceiptItem(
        name: item['name'] as String,
        cents: (item['cents'] as num).toInt(),
        sharedBy: (item['sharedBy'] as List<dynamic>).cast<String>().toList(),
      ),
  ],
);

Json _splitToJson(SplitDraft s) => {
  'mode': s.mode.name,
  'values': s.values,
  'items': [
    for (final i in s.items)
      {'name': i.name, 'cents': i.cents, 'sharedBy': i.sharedBy},
  ],
};

Person personFromJson(Json json) => Person(
  id: json['id'] as String,
  name: json['name'] as String,
  contact: json['contact'] as String? ?? '',
);

Json personToJson(Person p) => {
  'id': p.id,
  'name': p.name,
  'contact': p.contact,
};

Group groupFromJson(Json json) => Group(
  id: json['id'] as String,
  name: json['name'] as String,
  kind: GroupKind.values.byName(json['kind'] as String),
  color: json['color'] as int,
  members: (json['members'] as List<dynamic>).cast<String>().toList(),
  currency: Currency.values.byName(json['currency'] as String? ?? 'usd'),
  simplifies: json['simplifies'] as bool? ?? true,
  isArchived: json['isArchived'] as bool? ?? false,
);

Json groupToJson(Group g) => {
  'id': g.id,
  'name': g.name,
  'kind': g.kind.name,
  'color': g.color,
  'members': g.members,
  'currency': g.currency.name,
  'simplifies': g.simplifies,
  'isArchived': g.isArchived,
};

Expense expenseFromJson(Json json) => Expense(
  id: json['id'] as String,
  groupId: json['groupId'] as String,
  title: json['title'] as String,
  category: ExpenseCategory.values.byName(json['category'] as String),
  paidBy: _cents(json['paidBy']),
  shares: _cents(json['shares']),
  date: _date(json['date']),
  createdBy: json['createdBy'] as String? ?? me,
  split: _splitFromJson(json['split'] as Json? ?? const {}),
  note: json['note'] as String? ?? '',
  repeatId: json['repeatId'] as String?,
);

Json expenseToJson(Expense e) => {
  'id': e.id,
  'groupId': e.groupId,
  'title': e.title,
  'category': e.category.name,
  'paidBy': e.paidBy,
  'shares': e.shares,
  'date': e.date.toIso8601String(),
  'createdBy': e.createdBy,
  'split': _splitToJson(e.split),
  'note': e.note,
  'repeatId': e.repeatId,
};

Payment paymentFromJson(Json json) => Payment(
  id: json['id'] as String,
  groupId: json['groupId'] as String,
  from: json['from'] as String,
  to: json['to'] as String,
  cents: (json['cents'] as num).toInt(),
  date: _date(json['date']),
  method: PaymentMethod.values.byName(json['method'] as String? ?? 'cash'),
  note: json['note'] as String? ?? '',
);

Json paymentToJson(Payment p) => {
  'id': p.id,
  'groupId': p.groupId,
  'from': p.from,
  'to': p.to,
  'cents': p.cents,
  'date': p.date.toIso8601String(),
  'method': p.method.name,
  'note': p.note,
};

Comment commentFromJson(Json json) => Comment(
  id: json['id'] as String,
  expenseId: json['expenseId'] as String,
  author: json['author'] as String,
  text: json['text'] as String,
  date: _date(json['date']),
);

Json commentToJson(Comment c) => {
  'id': c.id,
  'expenseId': c.expenseId,
  'author': c.author,
  'text': c.text,
  'date': c.date.toIso8601String(),
};

RepeatingExpense repeatingFromJson(Json json) => RepeatingExpense(
  id: json['id'] as String,
  template: expenseFromJson(json['template'] as Json),
  frequency: RepeatFrequency.values.byName(json['frequency'] as String),
  day: json['day'] as int,
  nextDate: _date(json['nextDate']),
  isPaused: json['isPaused'] as bool? ?? false,
);

Json repeatingToJson(RepeatingExpense r) => {
  'id': r.id,
  'template': expenseToJson(r.template),
  'frequency': r.frequency.name,
  'day': r.day,
  'nextDate': r.nextDate.toIso8601String(),
  'isPaused': r.isPaused,
};
