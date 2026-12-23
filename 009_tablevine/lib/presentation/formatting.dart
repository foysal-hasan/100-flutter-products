import 'package:tablevine/core/core.dart';

import '../domain/clock.dart';

/// `1250` becomes `$12.50`, `4000` becomes `$40`.
String usd(int cents) =>
    Fmt.money(cents / 100, decimals: cents % 100 == 0 ? 0 : 2);

/// `Today`, `Tomorrow`, `Yesterday` or `Wed, 16 Dec`.
String dayLabel(DateTime d) =>
    switch (d.dateOnly.difference(Clock.now().dateOnly).inHours) {
      0 => 'Today',
      > 0 && <= 25 => 'Tomorrow',
      < 0 && >= -25 => 'Yesterday',
      _ => Fmt.weekday(d),
    };

String dateTimeLabel(DateTime d) => '${dayLabel(d)} at ${Fmt.time(d)}';

/// `1 guest`, `2 guests`. Pass [plural] for irregular nouns.
String countLabel(int count, String noun, [String? plural]) =>
    '$count ${count == 1 ? noun : plural ?? '${noun}s'}';

String priceLabel(int level) => r'$' * level;

/// `in 3 days`, `in 5 hours` or `in 20 min`.
String untilLabel(DateTime d) {
  final now = Clock.now();
  final diff = d.difference(now);
  final days = (d.dateOnly.difference(now.dateOnly).inHours / 24).round();
  if (days >= 1) return days == 1 ? 'tomorrow' : 'in $days days';
  return diff.inHours >= 1
      ? 'in ${countLabel(diff.inHours, 'hour')}'
      : 'in ${diff.inMinutes} min';
}

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// `Closed Mon and Tue` or `Open every day`.
String closedLabel(List<int> weekdays) => weekdays.isEmpty
    ? 'Open every day'
    : 'Closed ${([...weekdays]..sort()).map((d) => _weekdays[d - 1]).join(' and ')}';
