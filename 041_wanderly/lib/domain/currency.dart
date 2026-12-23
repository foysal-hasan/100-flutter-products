/// Currencies a trip or an expense can use, with indicative US dollar rates.
class Currency {
  const Currency(this.code, this.symbol, this.usd, {this.decimals = 2});

  final String code;
  final String symbol;

  /// Value of one unit in US dollars.
  final double usd;
  final int decimals;
}

abstract final class Currencies {
  static const all = [
    Currency('USD', r'$', 1),
    Currency('EUR', '€', 1.09),
    Currency('GBP', '£', 1.27),
    Currency('JPY', '¥', 0.0067, decimals: 0),
    Currency('MAD', 'MAD ', 0.1),
    Currency('ISK', 'kr ', 0.0073, decimals: 0),
    Currency('NOK', 'kr ', 0.094),
    Currency('NZD', r'NZ$', 0.6),
    Currency('PHP', '₱', 0.0175),
    Currency('VND', 'VND ', 0.00004, decimals: 0),
  ];

  static Currency of(String code) =>
      all.firstWhere((c) => c.code == code, orElse: () => all.first);

  /// Units of [to] bought by one unit of [from].
  static double rate(String from, String to) =>
      from == to ? 1 : of(from).usd / of(to).usd;
}
