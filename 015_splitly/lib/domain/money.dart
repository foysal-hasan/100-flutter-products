import 'package:splitly/core/core.dart';

/// Currencies a group can keep its books in.
enum Currency {
  usd(r'$'),
  eur('€'),
  gbp('£'),
  chf('CHF ');

  const Currency(this.symbol);

  final String symbol;

  String get code => name.toUpperCase();

  String format(int cents) => Fmt.money(cents / 100, symbol: symbol);
}

/// Cents from user input, or null when it is not an amount up to a million.
int? parseCents(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', ''));
  if (value == null || !value.isFinite || value < 0 || value > 1000000) {
    return null;
  }
  return (value * 100).round();
}

/// Text for an amount field.
String centsText(int cents) => (cents / 100).toStringAsFixed(2);
