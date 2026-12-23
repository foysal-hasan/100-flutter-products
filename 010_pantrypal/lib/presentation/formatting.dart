import 'package:pantrypal/core/core.dart';

import '../domain/clock.dart';
import '../domain/pantry_item.dart';
import 'cubits/preferences_cubit.dart';

extension MoneyContext on BuildContext {
  /// Formats cents in the chosen currency.
  String money(int cents, {bool whole = false}) => Fmt.money(
    cents / 100,
    symbol: select((PreferencesCubit c) => c.state.currency),
    decimals: whole ? 0 : 2,
  );
}

String dayLabel(DateTime d) => switch (daysUntil(d, Clock.now())) {
  0 => 'Today',
  1 => 'Tomorrow',
  -1 => 'Yesterday',
  _ => Fmt.weekday(d),
};

/// `Expired 2 days ago`, `Last day` or `4 days left`.
String expiryLabel(DateTime date) => switch (daysUntil(date, Clock.now())) {
  -1 => 'Expired yesterday',
  < 0 && final d => 'Expired ${-d} days ago',
  0 => 'Last day',
  1 => '1 day left',
  < 60 && final d => '$d days left',
  < 700 && final d => '${(d / 30).round()} months left',
  _ => 'Keeps for years',
};

/// `1 bottle`, `3 bottles`. Units are stored in the plural.
String amountLabel(int quantity, String unit) {
  if (quantity != 1) return '$quantity $unit';
  final singular = switch (unit) {
    'loaves' => 'loaf',
    'boxes' => 'box',
    'kg' || 'pcs' => unit == 'pcs' ? 'pc' : unit,
    _ => unit.endsWith('s') ? unit.substring(0, unit.length - 1) : unit,
  };
  return '1 $singular';
}

String countLabel(int count, String noun) =>
    '$count $noun${count == 1 ? '' : 's'}';

Color freshnessColor(Freshness? freshness) => switch (freshness) {
  Freshness.expired => const Color(0xFFD64545),
  Freshness.soon => const Color(0xFFD98A1F),
  Freshness.fresh => const Color(0xFF3E9B6E),
  null => const Color(0xFF8A9490),
};
