import 'dart:math' as math;

import 'package:tickerly/core/core.dart';

enum ChartRange {
  week('1W', 5),
  month('1M', 21),
  quarter('3M', 63),
  half('6M', 126),
  year('1Y', 250);

  const ChartRange(this.label, this.sessions);

  final String label;
  final int sessions;
}

/// One trading session.
class Candle extends Equatable {
  const Candle({
    required this.date,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.volume,
  });

  final DateTime date;
  final double open;
  final double high;
  final double low;
  final double close;
  final int volume;

  bool get isUp => close >= open;

  /// The session after a trade at [price].
  Candle tradedAt(double price) => Candle(
    date: date,
    open: open,
    high: math.max(high, price),
    low: math.min(low, price),
    close: price,
    volume: volume,
  );

  @override
  List<Object?> get props => [date, open, high, low, close, volume];
}

/// Cash paid per share to everyone who held the stock on [exDate].
class Dividend extends Equatable {
  const Dividend(this.exDate, this.amount);

  final DateTime exDate;
  final double amount;

  @override
  List<Object?> get props => [exDate, amount];
}

class Stock extends Entity {
  const Stock({
    required this.id,
    required this.name,
    required this.sector,
    required this.about,
    required this.candles,
    required this.sharesOutstanding,
    required this.earningsPerShare,
    this.dividends = const [],
  });

  /// Ticker symbol.
  @override
  final String id;
  final String name;
  final String sector;
  final String about;

  /// Oldest first; the last one is the current session.
  final List<Candle> candles;

  /// In millions.
  final double sharesOutstanding;

  /// Over the last twelve months. Negative for companies losing money.
  final double earningsPerShare;
  final List<Dividend> dividends;

  double get price => candles.last.close;
  double get previousClose =>
      candles.length < 2 ? price : candles[candles.length - 2].close;
  double get dayChange => previousClose == 0 ? 0 : price / previousClose - 1;

  double get marketCap => price * sharesOutstanding * 1e6;

  /// Price to earnings, or null for a company without profit.
  double? get peRatio =>
      earningsPerShare <= 0 ? null : price / earningsPerShare;

  /// Dividends of the last year relative to the price.
  double get dividendYield => price == 0
      ? 0
      : dividends.fold<double>(0, (s, d) => s + d.amount) / price;

  double get yearHigh => candles.map((c) => c.high).reduce(math.max);
  double get yearLow => candles.map((c) => c.low).reduce(math.min);

  int get averageVolume {
    final recent = range(ChartRange.month);
    return recent.fold<int>(0, (s, c) => s + c.volume) ~/ recent.length;
  }

  List<Candle> range(ChartRange range) => candles.length <= range.sessions
      ? candles
      : candles.sublist(candles.length - range.sessions);

  List<double> closes(ChartRange range) => [
    for (final c in this.range(range)) c.close,
  ];

  /// Close of the last session on or before [day], or null before the first.
  double? closeOn(DateTime day) {
    for (final c in candles.reversed) {
      if (!c.date.isAfter(day)) return c.close;
    }
    return null;
  }

  /// The stock with its current session moved to [price].
  Stock at(double price) => Stock(
    id: id,
    name: name,
    sector: sector,
    about: about,
    candles: [
      ...candles.take(candles.length - 1),
      candles.last.tradedAt(price),
    ],
    sharesOutstanding: sharesOutstanding,
    earningsPerShare: earningsPerShare,
    dividends: dividends,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    sector,
    about,
    candles,
    sharesOutstanding,
    earningsPerShare,
    dividends,
  ];
}

/// Relative change from the first to the last value.
double changeOver(List<double> values) =>
    values.isEmpty || values.first == 0 ? 0 : values.last / values.first - 1;

/// Average of the last [window] values at every point. Null until enough
/// values exist.
List<double?> movingAverage(List<double> values, int window) {
  var sum = 0.0;
  return [
    for (var i = 0; i < values.length; i++)
      () {
        sum += values[i];
        if (i >= window) sum -= values[i - window];
        return i >= window - 1 ? sum / window : null;
      }(),
  ];
}

/// Equal-weighted index of [stocks] over [range], starting at 1000.
List<double> marketIndex(List<Stock> stocks, ChartRange range) {
  if (stocks.isEmpty) return const [];
  final series = [for (final s in stocks) s.closes(range)];
  final length = series.map((s) => s.length).reduce(math.min);
  return [
    for (var i = 0; i < length; i++)
      1000 *
          series.fold<double>(0, (sum, s) => sum + s[i] / s.first) /
          series.length,
  ];
}
