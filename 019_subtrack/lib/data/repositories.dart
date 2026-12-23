import 'package:subtrack/core/core.dart';

import '../domain/subscription.dart';
import '../domain/wallet.dart';

double _number(Object? value) => (value! as num).toDouble();

DateTime _date(Object? value) => DateTime.parse(value! as String);

DateTime? _dateOrNull(Object? value) => value == null ? null : _date(value);

List<Json> _list(Object? value) =>
    (value as List<dynamic>? ?? const <dynamic>[]).cast<Json>();

RestRepository<Subscription> subscriptionRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/subscriptions',
      fromJson: (json) => Subscription(
        id: json['id'] as String,
        name: json['name'] as String,
        category: SubscriptionCategory.values.byName(
          json['category'] as String,
        ),
        price: _number(json['price']),
        cycle: BillingCycle.values.byName(json['cycle'] as String),
        firstBilled: _date(json['firstBilled']),
        status: SubscriptionStatus.values.byName(json['status'] as String),
        priceChanges: [
          for (final c in _list(json['priceChanges']))
            PriceChange(_date(c['from']), _number(c['price'])),
        ],
        history: [
          for (final c in _list(json['history']))
            StatusChange(
              _date(c['on']),
              SubscriptionStatus.values.byName(c['status'] as String),
              until: _dateOrNull(c['until']),
            ),
        ],
        hasTrial: json['hasTrial'] as bool? ?? false,
        noticeDays: json['noticeDays'] as int? ?? 0,
        yearlyPrice: (json['yearlyPrice'] as num?)?.toDouble(),
        cardId: json['cardId'] as String?,
        sharedWith: [
          ...(json['sharedWith'] as List<dynamic>? ?? const <dynamic>[])
              .cast<String>(),
        ],
        note: json['note'] as String? ?? '',
        replacedBy: json['replacedBy'] as String?,
      ),
      toJson: (s) => {
        'id': s.id,
        'name': s.name,
        'category': s.category.name,
        'price': s.price,
        'cycle': s.cycle.name,
        'firstBilled': s.firstBilled.toIso8601String(),
        'status': s.status.name,
        'priceChanges': [
          for (final c in s.priceChanges)
            {'from': c.from.toIso8601String(), 'price': c.price},
        ],
        'history': [
          for (final c in s.history)
            {
              'on': c.on.toIso8601String(),
              'status': c.status.name,
              'until': c.until?.toIso8601String(),
            },
        ],
        'hasTrial': s.hasTrial,
        'noticeDays': s.noticeDays,
        'yearlyPrice': s.yearlyPrice,
        'cardId': s.cardId,
        'sharedWith': s.sharedWith,
        'note': s.note,
        'replacedBy': s.replacedBy,
      },
    );

RestRepository<PaymentCard> cardRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/cards',
  fromJson: (json) => PaymentCard(
    id: json['id'] as String,
    label: json['label'] as String,
    lastDigits: json['lastDigits'] as String,
    expires: _date(json['expires']),
    color: json['color'] as int,
  ),
  toJson: (c) => {
    'id': c.id,
    'label': c.label,
    'lastDigits': c.lastDigits,
    'expires': c.expires.toIso8601String(),
    'color': c.color,
  },
);

RestRepository<Person> personRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/people',
  fromJson: (json) =>
      Person(id: json['id'] as String, name: json['name'] as String),
  toJson: (p) => {'id': p.id, 'name': p.name},
);

RestRepository<Settlement> settlementRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/settlements',
      fromJson: (json) => Settlement(
        id: json['id'] as String,
        personId: json['personId'] as String,
        amount: _number(json['amount']),
        date: _date(json['date']),
      ),
      toJson: (s) => {
        'id': s.id,
        'personId': s.personId,
        'amount': s.amount,
        'date': s.date.toIso8601String(),
      },
    );

RestRepository<UsageCheck> usageRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/checks',
  fromJson: (json) => UsageCheck(
    id: json['id'] as String,
    subscriptionId: json['subscriptionId'] as String,
    usage: Usage.values.byName(json['usage'] as String),
    date: _date(json['date']),
  ),
  toJson: (c) => {
    'id': c.id,
    'subscriptionId': c.subscriptionId,
    'usage': c.usage.name,
    'date': c.date.toIso8601String(),
  },
);
