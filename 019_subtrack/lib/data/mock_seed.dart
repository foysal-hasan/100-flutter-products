import 'package:subtrack/core/core.dart';

/// Twenty subscriptions, three cards and three people, relative to today.
final MockSeed mockSeed = _build(DateTime.now());

MockSeed _build(DateTime now) {
  DateTime at(int days) => DateTime(now.year, now.month, now.day + days);

  /// [renews] days from now is the next charge; billing began [periods] cycles
  /// earlier.
  Json sub(
    int n,
    String name,
    String category,
    double price,
    int renews, {
    String cycle = 'monthly',
    int periods = 14,
    String status = 'active',
    String card = 'k1',
    double? yearly,
    int notice = 0,
    bool trial = false,
    List<String> shared = const [],
    (int, double)? rise,
    String note = '',
    int? changedDaysAgo,
    int? untilDays,
  }) {
    final next = at(renews);
    final step = const {
      'monthly': 1,
      'quarterly': 3,
      'halfYearly': 6,
      'yearly': 12,
    }[cycle];
    final day = next.day > 28 ? 28 : next.day;
    final first = step == null
        ? at(renews - periods * 7)
        : DateTime(next.year, next.month - periods * step, day);
    return {
      'id': 'sub$n',
      'name': name,
      'category': category,
      'price': price,
      'cycle': cycle,
      'firstBilled': first.toIso8601String(),
      'status': status,
      'priceChanges': [
        if (rise != null)
          {'from': at(-rise.$1).toIso8601String(), 'price': rise.$2},
      ],
      'history': [
        if (changedDaysAgo != null)
          {
            'on': at(-changedDaysAgo).toIso8601String(),
            'status': status,
            'until': untilDays == null ? null : at(untilDays).toIso8601String(),
          },
      ],
      'hasTrial': trial,
      'noticeDays': notice,
      'yearlyPrice': yearly,
      'cardId': card,
      'sharedWith': shared,
      'note': note,
      'replacedBy': null,
    };
  }

  return {
    'subscriptions': [
      sub(
        1,
        'Streamly',
        'video',
        13.99,
        1,
        yearly: 159,
        shared: ['p1', 'p2'],
        rise: (19, 15.99),
      ),
      sub(2, 'Tunebox', 'music', 10.99, 3, yearly: 109, periods: 26),
      sub(
        3,
        'Pixelboard Pro',
        'work',
        144,
        6,
        cycle: 'yearly',
        periods: 2,
        card: 'k2',
      ),
      sub(4, 'Cloudnest 2 TB', 'cloud', 9.99, 8, yearly: 99, shared: ['p1']),
      sub(
        5,
        'Liftlab Gym',
        'fitness',
        35,
        34,
        notice: 30,
        rise: (130, 39),
        periods: 20,
        note: 'Cancel in writing at the front desk.',
      ),
      sub(
        6,
        'The Daily Ledger',
        'news',
        24,
        14,
        cycle: 'quarterly',
        periods: 5,
        notice: 14,
        card: 'k3',
      ),
      sub(7, 'Reelhouse', 'video', 8.99, 17, periods: 9),
      sub(8, 'Notewise', 'work', 6, 20, yearly: 60, card: 'k2'),
      sub(9, 'Calmspace', 'fitness', 59.99, 24, cycle: 'yearly', periods: 1),
      sub(
        10,
        'Podgarden',
        'music',
        4.99,
        26,
        status: 'paused',
        changedDaysAgo: 20,
        untilDays: 40,
      ),
      sub(
        11,
        'Kinoclub',
        'video',
        12.5,
        28,
        status: 'cancelled',
        changedDaysAgo: 96,
        untilDays: -65,
      ),
      sub(
        12,
        'Playloft',
        'games',
        13.99,
        12,
        yearly: 119,
        shared: ['p2', 'p3'],
        periods: 7,
      ),
      sub(13, 'Vaultkey', 'cloud', 36, 90, cycle: 'yearly', periods: 3),
      sub(
        14,
        'Greenbox Recipes',
        'food',
        24,
        4,
        cycle: 'weekly',
        periods: 11,
        notice: 5,
        shared: ['p1'],
      ),
      sub(15, 'Beanpost Coffee', 'food', 18, 9, periods: 6),
      sub(16, 'Longread', 'news', 5, 21, yearly: 50, card: 'k3', periods: 10),
      sub(
        17,
        'Draftly',
        'work',
        11,
        5,
        trial: true,
        periods: 0,
        yearly: 99,
        card: 'k2',
      ),
      sub(18, 'Animora', 'video', 7.99, 12, trial: true, periods: 0),
      sub(
        19,
        'Quest Pass',
        'games',
        6.99,
        2,
        status: 'cancelled',
        changedDaysAgo: 40,
        untilDays: -28,
      ),
      sub(20, 'Stridemate', 'fitness', 5.99, 15, yearly: 49, periods: 8),
    ],
    'cards': [
      _card('k1', 'Everyday card', '4417', _addYears(now, 2), 0xFFDB2777),
      _card('k2', 'Work card', '0926', _addYears(now, 1), 0xFF0EA5E9),
      _card('k3', 'Old credit card', '7730', now, 0xFF7C3AED),
    ],
    'people': [
      for (final (id, name) in const [
        ('p1', 'Nadia Holm'),
        ('p2', 'Leo Barros'),
        ('p3', 'Imani Cole'),
      ])
        {'id': id, 'name': name},
    ],
    'settlements': [
      {
        'id': 's1',
        'personId': 'p2',
        'amount': 9.99,
        'date': DateTime(now.year, now.month - 1, 20).toIso8601String(),
      },
      {
        'id': 's2',
        'personId': 'p1',
        'amount': 58.32,
        'date': DateTime(now.year, now.month - 1, 27).toIso8601String(),
      },
    ],
    'checks': [
      for (final (i, (sub, usage, ago)) in const [
        ('sub1', 'often', 12),
        ('sub2', 'often', 12),
        ('sub4', 'often', 12),
        ('sub7', 'rarely', 12),
        ('sub12', 'sometimes', 12),
        ('sub16', 'rarely', 12),
        ('sub8', 'often', 75),
      ].indexed)
        {
          'id': 'c$i',
          'subscriptionId': sub,
          'usage': usage,
          'date': at(-ago).toIso8601String(),
        },
    ],
  };
}

DateTime _addYears(DateTime date, int years) =>
    DateTime(date.year + years, date.month);

Json _card(
  String id,
  String label,
  String digits,
  DateTime expires,
  int color,
) => {
  'id': id,
  'label': label,
  'lastDigits': digits,
  'expires': DateTime(expires.year, expires.month).toIso8601String(),
  'color': color,
};
