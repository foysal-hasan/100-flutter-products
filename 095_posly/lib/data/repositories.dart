import 'package:posly/core/core.dart';

import '../domain/customer.dart';
import '../domain/item.dart';
import '../domain/shift.dart';

RestRepository<Item> itemRepository(ApiClient api) => RestRepository<Item>(
  api: api,
  path: '/items',
  fromJson: (j) => Item(
    id: j['id'] as String,
    name: j['name'] as String,
    category: j['category'] as String,
    priceCents: j['priceCents'] as int,
    groupIds: (j['groupIds'] as List<dynamic>? ?? const []).cast<String>(),
    stock: j['stock'] as int?,
    isActive: j['isActive'] as bool? ?? true,
  ),
  toJson: (i) => {
    'id': i.id,
    'name': i.name,
    'category': i.category,
    'priceCents': i.priceCents,
    'groupIds': i.groupIds,
    'stock': i.stock,
    'isActive': i.isActive,
  },
);

RestRepository<OptionGroup> optionGroupRepository(ApiClient api) =>
    RestRepository<OptionGroup>(
      api: api,
      path: '/option_groups',
      fromJson: (j) => OptionGroup(
        id: j['id'] as String,
        name: j['name'] as String,
        isSingle: j['isSingle'] as bool,
        options: [
          for (final o in (j['options'] as List<dynamic>).cast<Json>())
            ItemOption(o['name'] as String, o['priceCents'] as int),
        ],
      ),
      toJson: (g) => {
        'id': g.id,
        'name': g.name,
        'isSingle': g.isSingle,
        'options': [
          for (final o in g.options)
            {'name': o.name, 'priceCents': o.priceCents},
        ],
      },
    );

RestRepository<Customer> customerRepository(ApiClient api) =>
    RestRepository<Customer>(
      api: api,
      path: '/customers',
      fromJson: (j) => Customer(
        id: j['id'] as String,
        name: j['name'] as String,
        phone: j['phone'] as String,
        points: j['points'] as int,
        note: j['note'] as String? ?? '',
      ),
      toJson: (c) => {
        'id': c.id,
        'name': c.name,
        'phone': c.phone,
        'points': c.points,
        'note': c.note,
      },
    );

RestRepository<Shift> shiftRepository(ApiClient api) => RestRepository<Shift>(
  api: api,
  path: '/shifts',
  fromJson: (j) => Shift(
    id: j['id'] as String,
    openedAt: DateTime.parse(j['openedAt'] as String),
    openedBy: j['openedBy'] as String,
    floatCents: j['floatCents'] as int,
    movements: [
      for (final m in (j['movements'] as List<dynamic>).cast<Json>())
        CashMovement(
          cents: m['cents'] as int,
          reason: m['reason'] as String,
          staff: m['staff'] as String,
          at: DateTime.parse(m['at'] as String),
        ),
    ],
    closedAt: j['closedAt'] == null
        ? null
        : DateTime.parse(j['closedAt'] as String),
    closedBy: j['closedBy'] as String? ?? '',
    countedCents: j['countedCents'] as int?,
    note: j['note'] as String? ?? '',
  ),
  toJson: (s) => {
    'id': s.id,
    'openedAt': s.openedAt.toIso8601String(),
    'openedBy': s.openedBy,
    'floatCents': s.floatCents,
    'movements': [
      for (final m in s.movements)
        {
          'cents': m.cents,
          'reason': m.reason,
          'staff': m.staff,
          'at': m.at.toIso8601String(),
        },
    ],
    'closedAt': s.closedAt?.toIso8601String(),
    'closedBy': s.closedBy,
    'countedCents': s.countedCents,
    'note': s.note,
  },
);
