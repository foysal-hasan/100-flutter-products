import 'package:ridewave/core/core.dart';

import '../domain/support.dart';
import '../domain/wallet.dart';

RestRepository<PaymentMethod> paymentRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/payment_methods',
      fromJson: (json) => PaymentMethod(
        id: json['id'] as String,
        kind: PaymentKind.values.byName(json['kind'] as String),
        brand: json['brand'] as String,
        last4: json['last4'] as String,
        expiryMonth: json['expiryMonth'] as int,
        expiryYear: json['expiryYear'] as int,
        isDefault: json['isDefault'] as bool,
      ),
      toJson: (m) => {
        'id': m.id,
        'kind': m.kind.name,
        'brand': m.brand,
        'last4': m.last4,
        'expiryMonth': m.expiryMonth,
        'expiryYear': m.expiryYear,
        'isDefault': m.isDefault,
      },
    );

RestRepository<WalletEntry> walletRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/wallet_entries',
  fromJson: (json) => WalletEntry(
    id: json['id'] as String,
    title: json['title'] as String,
    cents: json['cents'] as int,
    date: DateTime.parse(json['date'] as String),
    rideId: json['rideId'] as String?,
  ),
  toJson: (e) => {
    'id': e.id,
    'title': e.title,
    'cents': e.cents,
    'date': e.date.toIso8601String(),
    'rideId': e.rideId,
  },
);

RestRepository<Ticket> ticketRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/tickets',
  fromJson: (json) => Ticket(
    id: json['id'] as String,
    rideId: json['rideId'] as String,
    topic: TicketTopic.values.byName(json['topic'] as String),
    messages: [
      for (final m in (json['messages'] as List<dynamic>).cast<Json>())
        TicketMessage(
          text: m['text'] as String,
          at: DateTime.parse(m['at'] as String),
          fromRider: m['fromRider'] as bool,
        ),
    ],
    resolved: json['resolved'] as bool,
  ),
  toJson: (t) => {
    'id': t.id,
    'rideId': t.rideId,
    'topic': t.topic.name,
    'messages': [
      for (final m in t.messages)
        {
          'text': m.text,
          'at': m.at.toIso8601String(),
          'fromRider': m.fromRider,
        },
    ],
    'resolved': t.resolved,
  },
);

RestRepository<TrustedContact> contactRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/contacts',
      fromJson: (json) => TrustedContact(
        id: json['id'] as String,
        name: json['name'] as String,
        phone: json['phone'] as String,
        autoShare: json['autoShare'] as bool,
      ),
      toJson: (c) => {
        'id': c.id,
        'name': c.name,
        'phone': c.phone,
        'autoShare': c.autoShare,
      },
    );
