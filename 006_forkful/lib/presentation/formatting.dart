import 'package:forkful/core/core.dart';

import '../domain/clock.dart';
import '../domain/restaurant.dart';

/// `1250` becomes `$12.50`.
String usd(int cents) => Fmt.money(cents / 100);

/// `4000` becomes `$40`.
String usdWhole(int cents) => Fmt.money(cents / 100, decimals: 0);

/// `Today`, `Yesterday`, `Tomorrow` or a short date.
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

String hoursLabel(int minutes) =>
    Fmt.time(DateTime(2000, 1, 1, (minutes ~/ 60) % 24, minutes % 60));

String opensLabel(Restaurant r) {
  final next = r.nextOpening(Clock.now());
  return 'Opens ${dayLabel(next).toLowerCase()} at ${Fmt.time(next)}';
}

String priceTierLabel(int tier) => r'$' * tier;
