import 'package:invoicely/core/core.dart';

import '../domain/client.dart';
import '../domain/document.dart';
import '../domain/estimate.dart';
import '../domain/invoice.dart';
import '../domain/recurring.dart';
import '../domain/work.dart';

double _number(Object? value) => (value! as num).toDouble();

DateTime _date(Object? value) => DateTime.parse(value! as String);

DateTime? _dateOrNull(Object? value) => value == null ? null : _date(value);

Totals _totalsFrom(Json json) => Totals(
  items: [
    for (final item in (json['items'] as List<dynamic>).cast<Json>())
      LineItem(
        description: item['description'] as String,
        quantity: _number(item['quantity']),
        rate: _number(item['rate']),
        taxable: item['taxable'] as bool? ?? true,
      ),
  ],
  taxPercent: _number(json['taxPercent']),
  discountPercent: _number(json['discountPercent']),
);

Json _totalsTo(Totals totals) => {
  'items': [
    for (final item in totals.items)
      {
        'description': item.description,
        'quantity': item.quantity,
        'rate': item.rate,
        'taxable': item.taxable,
      },
  ],
  'taxPercent': totals.taxPercent,
  'discountPercent': totals.discountPercent,
};

RestRepository<Client> clientRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/clients',
  fromJson: (json) => Client(
    id: json['id'] as String,
    name: json['name'] as String,
    company: json['company'] as String,
    email: json['email'] as String,
    phone: json['phone'] as String? ?? '',
    address: json['address'] as String? ?? '',
    hourlyRate: _number(json['hourlyRate']),
    termDays: json['termDays'] as int,
  ),
  toJson: (c) => {
    'id': c.id,
    'name': c.name,
    'company': c.company,
    'email': c.email,
    'phone': c.phone,
    'address': c.address,
    'hourlyRate': c.hourlyRate,
    'termDays': c.termDays,
  },
);

RestRepository<Invoice> invoiceRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/invoices',
  fromJson: (json) => Invoice(
    id: json['id'] as String,
    number: json['number'] as int,
    clientId: json['clientId'] as String,
    totals: _totalsFrom(json),
    issued: _date(json['issued']),
    due: _date(json['due']),
    sentOn: _dateOrNull(json['sentOn']),
    voidedOn: _dateOrNull(json['voidedOn']),
    reminders: [
      for (final on in json['reminders'] as List<dynamic>? ?? const <dynamic>[])
        _date(on),
    ],
    note: json['note'] as String? ?? '',
    estimateId: json['estimateId'] as String?,
    recurringId: json['recurringId'] as String?,
  ),
  toJson: (i) => {
    'id': i.id,
    'number': i.number,
    'clientId': i.clientId,
    ..._totalsTo(i.totals),
    'issued': i.issued.toIso8601String(),
    'due': i.due.toIso8601String(),
    'sentOn': i.sentOn?.toIso8601String(),
    'voidedOn': i.voidedOn?.toIso8601String(),
    'reminders': [for (final on in i.reminders) on.toIso8601String()],
    'note': i.note,
    'estimateId': i.estimateId,
    'recurringId': i.recurringId,
  },
);

RestRepository<Payment> paymentRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/payments',
  fromJson: (json) => Payment(
    id: json['id'] as String,
    invoiceId: json['invoiceId'] as String,
    amount: _number(json['amount']),
    date: _date(json['date']),
    method: PaymentMethod.values.byName(json['method'] as String),
    reference: json['reference'] as String? ?? '',
  ),
  toJson: (p) => {
    'id': p.id,
    'invoiceId': p.invoiceId,
    'amount': p.amount,
    'date': p.date.toIso8601String(),
    'method': p.method.name,
    'reference': p.reference,
  },
);

RestRepository<Estimate> estimateRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/estimates',
  fromJson: (json) => Estimate(
    id: json['id'] as String,
    number: json['number'] as int,
    clientId: json['clientId'] as String,
    title: json['title'] as String,
    totals: _totalsFrom(json),
    issued: _date(json['issued']),
    validUntil: _date(json['validUntil']),
    answer: EstimateStatus.values.byName(json['answer'] as String),
    answeredOn: _dateOrNull(json['answeredOn']),
    invoiceId: json['invoiceId'] as String?,
    note: json['note'] as String? ?? '',
  ),
  toJson: (e) => {
    'id': e.id,
    'number': e.number,
    'clientId': e.clientId,
    'title': e.title,
    ..._totalsTo(e.totals),
    'issued': e.issued.toIso8601String(),
    'validUntil': e.validUntil.toIso8601String(),
    'answer': e.answer.name,
    'answeredOn': e.answeredOn?.toIso8601String(),
    'invoiceId': e.invoiceId,
    'note': e.note,
  },
);

RestRepository<RecurringInvoice> recurringRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/recurring',
      fromJson: (json) => RecurringInvoice(
        id: json['id'] as String,
        title: json['title'] as String,
        clientId: json['clientId'] as String,
        totals: _totalsFrom(json),
        cadence: Cadence.values.byName(json['cadence'] as String),
        nextOn: _date(json['nextOn']),
        anchorDay: json['anchorDay'] as int,
        termDays: json['termDays'] as int,
        paused: json['paused'] as bool,
      ),
      toJson: (r) => {
        'id': r.id,
        'title': r.title,
        'clientId': r.clientId,
        ..._totalsTo(r.totals),
        'cadence': r.cadence.name,
        'nextOn': r.nextOn.toIso8601String(),
        'anchorDay': r.anchorDay,
        'termDays': r.termDays,
        'paused': r.paused,
      },
    );

RestRepository<TimeEntry> timeRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/time',
  fromJson: (json) => TimeEntry(
    id: json['id'] as String,
    clientId: json['clientId'] as String,
    task: json['task'] as String,
    minutes: json['minutes'] as int,
    rate: _number(json['rate']),
    date: _date(json['date']),
    billable: json['billable'] as bool,
    invoiceId: json['invoiceId'] as String?,
  ),
  toJson: (t) => {
    'id': t.id,
    'clientId': t.clientId,
    'task': t.task,
    'minutes': t.minutes,
    'rate': t.rate,
    'date': t.date.toIso8601String(),
    'billable': t.billable,
    'invoiceId': t.invoiceId,
  },
);

RestRepository<Expense> expenseRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/expenses',
  fromJson: (json) => Expense(
    id: json['id'] as String,
    vendor: json['vendor'] as String,
    category: ExpenseCategory.values.byName(json['category'] as String),
    amount: _number(json['amount']),
    date: _date(json['date']),
    clientId: json['clientId'] as String?,
    invoiceId: json['invoiceId'] as String?,
  ),
  toJson: (e) => {
    'id': e.id,
    'vendor': e.vendor,
    'category': e.category.name,
    'amount': e.amount,
    'date': e.date.toIso8601String(),
    'clientId': e.clientId,
    'invoiceId': e.invoiceId,
  },
);

RestRepository<CatalogueItem> catalogueRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/catalogue',
      fromJson: (json) => CatalogueItem(
        id: json['id'] as String,
        name: json['name'] as String,
        rate: _number(json['rate']),
        unit: json['unit'] as String,
        taxable: json['taxable'] as bool,
      ),
      toJson: (c) => {
        'id': c.id,
        'name': c.name,
        'rate': c.rate,
        'unit': c.unit,
        'taxable': c.taxable,
      },
    );
