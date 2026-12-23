import 'dart:math' as math;

import 'package:currencygo/core/core.dart';

/// A currency quoted as units per one US dollar. Its [id] is the ISO code.
class Currency extends Entity {
  const Currency({
    required this.id,
    required this.name,
    required this.symbol,
    required this.history,
    this.region = '',
    this.decimals = 2,
    this.tipping = '',
    this.favourite = false,
  });

  @override
  final String id;
  final String name;
  final String symbol;
  final String region;

  /// Minor-unit digits: zero for the yen, two for most.
  final int decimals;

  /// Local tipping custom.
  final String tipping;

  /// Daily rates, oldest first.
  final List<double> history;
  final bool favourite;

  double get rate => history.isEmpty ? 0 : history.last;

  double convert(double amount, Currency to) =>
      rate == 0 ? 0 : amount / rate * to.rate;

  /// Rounds [value] to the smallest coin.
  double round(double value) {
    final scale = math.pow(10, decimals);
    return (value * scale).round() / scale;
  }

  String format(double value) =>
      '${value < 0 ? '-' : ''}$symbol'
      '${Fmt.number(round(value.abs()), decimals: decimals)}';

  /// Cross rates of one unit of this currency in [other] over the shared history.
  List<double> historyAgainst(Currency other) {
    final days = math.min(history.length, other.history.length);
    final mine = history.sublist(history.length - days);
    final theirs = other.history.sublist(other.history.length - days);
    return [
      for (var i = 0; i < days; i++) mine[i] == 0 ? 0 : theirs[i] / mine[i],
    ];
  }

  bool matches(String query) =>
      '$id $name $region'.toLowerCase().contains(query.trim().toLowerCase());

  Currency copyWith({bool? favourite}) => Currency(
    id: id,
    name: name,
    symbol: symbol,
    history: history,
    region: region,
    decimals: decimals,
    tipping: tipping,
    favourite: favourite ?? this.favourite,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    symbol,
    history,
    region,
    decimals,
    tipping,
    favourite,
  ];
}

/// Relative change between the first and last value; zero without data.
double relativeChange(List<double> values) =>
    values.length < 2 || values.first == 0 ? 0 : values.last / values.first - 1;

/// High, low and average of a period.
class RateStats {
  RateStats(this.values);

  final List<double> values;

  double get high => values.isEmpty ? 0 : values.reduce(math.max);
  double get low => values.isEmpty ? 0 : values.reduce(math.min);
  double get average =>
      values.isEmpty ? 0 : values.reduce((a, b) => a + b) / values.length;
  double get change => relativeChange(values);

  /// Where today sits between low (0) and high (1).
  double get position =>
      values.isEmpty || high == low ? 0.5 : (values.last - low) / (high - low);

  String get verdict => position >= 0.75
      ? 'Close to the best rate of this period'
      : position <= 0.25
      ? 'Close to the weakest rate of this period'
      : 'Around the middle of this period';
}

/// Picks four to six significant digits depending on size.
String formatRate(double rate) => Fmt.number(
  rate,
  decimals: rate >= 1000
      ? 0
      : rate >= 100
      ? 2
      : rate >= 0.1
      ? 4
      : 5,
);

/// A shortcut for converting local prices in your head.
class MentalRule {
  const MentalRule(this.text, this.error);

  /// [rate] is local units per unit of the home currency.
  factory MentalRule.forRate(double rate) {
    if (rate <= 0) return const MentalRule('No rate available', 0);
    final divides = rate >= 1;
    final exact = divides ? rate : 1 / rate;
    final scale = math.pow(10, (math.log(exact) / math.ln10).floor());
    var best = scale.toDouble();
    for (final step in [
      1,
      1.2,
      1.25,
      1.5,
      2,
      2.5,
      3,
      3.5,
      4,
      5,
      6,
      7,
      8,
      9,
      10,
    ]) {
      final candidate = step * scale.toDouble();
      if ((candidate - exact).abs() < (best - exact).abs()) best = candidate;
    }
    final number = Fmt.number(
      best,
      decimals: best == best.roundToDouble() ? 0 : (best * 10 % 1 == 0 ? 1 : 2),
    );
    final error = divides ? exact / best - 1 : best / exact - 1;
    if (best == 1) return MentalRule('Treat prices as your own', error);
    return MentalRule(
      divides ? 'Divide by $number' : 'Multiply by $number',
      error,
    );
  }

  final String text;

  /// Relative error of the shortcut; positive means it overstates the price.
  final double error;
}
