import 'package:satoshi_view/core/core.dart';

/// Currencies the app can display values in.
enum DisplayCurrency {
  usd(r'$', 1),
  eur('€', 1.08),
  gbp('£', 1.27),
  btc('BTC', null);

  const DisplayCurrency(this.symbol, this.usdRate);

  final String symbol;

  /// USD per unit. Null for bitcoin, which follows the market.
  final double? usdRate;

  String get code => name.toUpperCase();
}

/// Formats USD values in the chosen currency.
class MoneyFormat {
  const MoneyFormat({required this.currency, required this.bitcoinPrice});

  final DisplayCurrency currency;
  final double bitcoinPrice;

  double get _rate => currency.usdRate ?? bitcoinPrice;

  double fromUsd(double usd) => _rate <= 0 ? 0 : usd / _rate;
  double toUsd(double value) => value * _rate;

  /// Portfolio values: two decimals, or up to eight for bitcoin.
  String value(double usd) => currency == DisplayCurrency.btc
      ? '${fromUsd(usd).toStringAsFixed(5)} BTC'
      : Fmt.money(fromUsd(usd), symbol: currency.symbol);

  /// Unit prices keep more decimals for cheap coins.
  String price(double usd) {
    final v = fromUsd(usd);
    if (currency == DisplayCurrency.btc) return '${v.toStringAsFixed(8)} BTC';
    return Fmt.money(
      v,
      symbol: currency.symbol,
      decimals: v.abs() < 1
          ? 4
          : v.abs() < 10
          ? 3
          : 2,
    );
  }

  String signed(double usd) => '${usd < 0 ? '-' : '+'}${value(usd.abs())}';
}

/// Converts between assets quoted in the same currency.
double convert(
  double amount, {
  required double fromPrice,
  required double toPrice,
}) => toPrice <= 0 ? 0 : amount * fromPrice / toPrice;

/// Up to eight decimals without trailing zeros.
String formatAmount(double amount) {
  final fixed = amount.toStringAsFixed(
    amount.abs() >= 1000
        ? 2
        : amount.abs() >= 1
        ? 4
        : 8,
  );
  return fixed.contains('.')
      ? fixed.replaceFirst(RegExp(r'\.?0+$'), '')
      : fixed;
}
