final seedNow = DateTime.now();

String ago({int days = 0, int hours = 0}) =>
    seedNow.subtract(Duration(days: days, hours: hours)).toIso8601String();

final seedEvents = [
  for (final (i, (action, id, title, detail, hours)) in const [
    ('copied', 'k2', 'Northbank', 'Password', 1),
    ('revealed', 'c1', 'Everyday card', 'Card number', 2),
    ('copied', 'k8', 'Codeshelf', 'One-time code', 5),
    ('copied', 'k8', 'Codeshelf', 'Password', 5),
    ('copied', 'k14', 'Fitline', 'Username', 22),
    ('revealed', 'w1', 'Home network', 'Password', 27),
    ('edited', 'k1', 'Mailbird', 'New password', 72),
    ('copied', 'k11', 'Stayza', 'Password', 75),
    ('trashed', 't1', 'Old forum', '', 96),
    ('copied', 'k4', 'Taskforge', 'Password', 99),
    ('edited', 'k8', 'Codeshelf', 'New password', 168),
    ('created', 'k14', 'Fitline', '', 432),
    ('edited', 'k6', 'Coinleaf', 'New password', 480),
    ('trashed', 't2', 'Previous flat Wi-Fi', '', 528),
  ].indexed)
    {
      'id': 'e$i',
      'at': ago(hours: hours),
      'action': action,
      'title': title,
      'itemId': id,
      'detail': detail,
    },
];
