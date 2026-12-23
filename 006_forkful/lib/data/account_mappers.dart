import 'package:forkful/core/core.dart';

import '../domain/address.dart';
import '../domain/payment_card.dart';
import '../domain/voucher.dart';

RestRepository<Address> addressRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/addresses',
  fromJson: (j) => Address(
    id: j['id'] as String,
    kind: AddressKind.values.byName(j['kind'] as String),
    label: j['label'] as String,
    street: j['street'] as String,
    details: j['details'] as String,
    instructions: j['instructions'] as String,
    isDefault: j['isDefault'] as bool,
  ),
  toJson: (a) => {
    'id': a.id,
    'kind': a.kind.name,
    'label': a.label,
    'street': a.street,
    'details': a.details,
    'instructions': a.instructions,
    'isDefault': a.isDefault,
  },
);

RestRepository<PaymentCard> cardRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/cards',
  fromJson: (j) => PaymentCard(
    id: j['id'] as String,
    network: j['network'] as String,
    last4: j['last4'] as String,
    holder: j['holder'] as String,
    expiryMonth: j['expiryMonth'] as int,
    expiryYear: j['expiryYear'] as int,
    isDefault: j['isDefault'] as bool,
  ),
  toJson: (c) => {
    'id': c.id,
    'network': c.network,
    'last4': c.last4,
    'holder': c.holder,
    'expiryMonth': c.expiryMonth,
    'expiryYear': c.expiryYear,
    'isDefault': c.isDefault,
  },
);

RestRepository<Voucher> voucherRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/vouchers',
  fromJson: (j) => Voucher(
    id: j['id'] as String,
    code: j['code'] as String,
    title: j['title'] as String,
    kind: VoucherKind.values.byName(j['kind'] as String),
    value: j['value'] as int,
    cap: j['cap'] as int?,
    minSpend: j['minSpend'] as int,
    cuisine: j['cuisine'] as String?,
    pointsCost: j['pointsCost'] as int,
    expiresAt: DateTime.parse(j['expiresAt'] as String),
    usedAt: switch (j['usedAt']) {
      final String s => DateTime.parse(s),
      _ => null,
    },
  ),
  toJson: (v) => {
    'id': v.id,
    'code': v.code,
    'title': v.title,
    'kind': v.kind.name,
    'value': v.value,
    'cap': v.cap,
    'minSpend': v.minSpend,
    'cuisine': v.cuisine,
    'pointsCost': v.pointsCost,
    'expiresAt': v.expiresAt.toIso8601String(),
    'usedAt': v.usedAt?.toIso8601String(),
  },
);
