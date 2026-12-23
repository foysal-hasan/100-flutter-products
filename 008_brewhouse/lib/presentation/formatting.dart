import 'package:brewhouse/core/core.dart';

import '../domain/clock.dart';
import '../domain/store.dart';

/// `360` becomes `$3.60`.
String usd(int cents) => Fmt.money(cents / 100);

String usdWhole(int cents) => Fmt.money(cents / 100, decimals: 0);

/// `Today`, `Tomorrow`, `Yesterday` or `Wed, 16 Dec`.
String dayLabel(DateTime d) =>
    switch (d.dateOnly.difference(Clock.now().dateOnly).inHours) {
      0 => 'Today',
      > 0 && <= 25 => 'Tomorrow',
      < 0 && >= -25 => 'Yesterday',
      _ => Fmt.weekday(d),
    };

String agoLabel(DateTime d) {
  final diff = Clock.now().difference(d);
  if (diff.inMinutes < 1) return 'Now';
  if (diff.inHours < 1) return '${diff.inMinutes}m ago';
  if (diff.inDays < 1) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return Fmt.dayMonth(d);
}

String countLabel(int count, String noun) =>
    '$count $noun${count == 1 ? '' : 's'}';

/// `Open until 19:00` or `Opens tomorrow at 07:00`.
String openLabel(Store store) {
  final now = Clock.now();
  if (store.isOpenAt(now)) {
    return 'Open until ${Fmt.time(store.closesOn(now))}';
  }
  final next = store.nextOpening(now);
  if (next == null) return 'Closed';
  final day = dayLabel(next);
  return 'Opens ${day.contains(',') ? 'on $day' : day.toLowerCase()} '
      'at ${Fmt.time(next)}';
}
