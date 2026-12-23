import 'package:pipeline_crm/core/core.dart';

import 'mock_seed.dart';

Json _item(
  String id,
  String name,
  String unit,
  int priceCents, [
  bool active = true,
]) => {
  'id': id,
  'name': name,
  'unit': unit,
  'priceCents': priceCents,
  'isActive': active,
};

final List<Json> seedCatalog = [
  _item('p1', 'Platform licence', 'year', 1200000),
  _item('p2', 'User seat', 'seat / year', 24000),
  _item('p3', 'Vehicle tracker', 'device', 14900),
  _item('p4', 'Climate sensor', 'device', 8950),
  _item('p5', 'Onboarding package', 'project', 350000),
  _item('p6', 'Data migration', 'day', 98000),
  _item('p7', 'Training workshop', 'day', 120000),
  _item('p8', 'Priority support', 'year', 480000),
  _item('p9', 'Custom integration', 'day', 110000),
  _item('p10', 'Legacy gateway', 'device', 42000, false),
];

Json _quote(
  String id,
  String number,
  String deal,
  String status,
  Map<String, int> items, {
  double discount = 0,
  required int created,
  required int valid,
}) => {
  'id': id,
  'number': number,
  'dealId': deal,
  'status': status,
  'discount': discount,
  'tax': 0,
  'createdAt': seedDay(-created),
  'validUntil': seedDay(valid),
  'lines': [
    for (final MapEntry(:key, :value) in items.entries)
      {
        for (final field in ['name', 'unit', 'priceCents'])
          field: seedCatalog.firstWhere((i) => i['id'] == key)[field],
        'itemId': key,
        'quantity': value,
      },
  ],
};

final List<Json> seedQuotes = [
  _quote(
    'q8',
    'Q-1008',
    'd16',
    'draft',
    {'p2': 20, 'p5': 1},
    created: 1,
    valid: 29,
  ),
  _quote(
    'q7',
    'Q-1007',
    'd2',
    'pending',
    {'p4': 120, 'p1': 1, 'p7': 3},
    discount: 18,
    created: 3,
    valid: 27,
  ),
  _quote(
    'q6',
    'Q-1006',
    'd1',
    'sent',
    {'p3': 140, 'p1': 1, 'p5': 1, 'p2': 60},
    discount: 8,
    created: 5,
    valid: 4,
  ),
  _quote(
    'q5',
    'Q-1005',
    'd13',
    'sent',
    {'p1': 3, 'p8': 2, 'p9': 16},
    discount: 5,
    created: 11,
    valid: 19,
  ),
  _quote(
    'q4',
    'Q-1004',
    'd15',
    'sent',
    {'p4': 90, 'p1': 1},
    created: 34,
    valid: -4,
  ),
  _quote(
    'q3',
    'Q-1003',
    'd20',
    'accepted',
    {'p1': 2, 'p2': 90, 'p6': 7},
    created: 24,
    valid: 6,
  ),
  _quote(
    'q2',
    'Q-1002',
    'd8',
    'accepted',
    {'p2': 45, 'p8': 1},
    created: 19,
    valid: 11,
  ),
  _quote(
    'q1',
    'Q-1001',
    'd10',
    'declined',
    {'p1': 2, 'p2': 80},
    created: 40,
    valid: -10,
  ),
];
