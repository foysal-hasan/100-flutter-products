import 'package:satoshi_view/core/core.dart';

enum ChartRange {
  week('7D', 7),
  month('30D', 30),
  quarter('90D', 90),
  year('1Y', 365);

  const ChartRange(this.label, this.days);

  final String label;
  final int days;
}

class Coin extends Entity {
  const Coin({
    required this.id,
    required this.name,
    required this.color,
    required this.category,
    required this.about,
    required this.supply,
    required this.maxSupply,
    required this.closes,
  });

  /// Ticker symbol.
  @override
  final String id;
  final String name;
  final int color;
  final String category;
  final String about;
  final double supply;

  /// Null when the supply has no cap.
  final double? maxSupply;

  /// Daily closes in USD, oldest first. The last one is today.
  final List<double> closes;

  double get lastClose => closes.last;

  /// The last [ChartRange.days] closes, ending with [live] when given.
  List<double> range(ChartRange range, {double? live}) {
    final values = closes.length <= range.days
        ? closes
        : closes.sublist(closes.length - range.days);
    return live == null ? values : [...values.take(values.length - 1), live];
  }

  double changeOver(ChartRange value, double price) {
    final first = range(value).first;
    return first == 0 ? 0 : price / first - 1;
  }

  double dayChange(double price) =>
      closes.length < 2 || closes[closes.length - 2] == 0
      ? 0
      : price / closes[closes.length - 2] - 1;

  /// Close on [day], clamped to the known history.
  double priceOn(DateTime day, DateTime today) {
    final ago = DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime.utc(day.year, day.month, day.day)).inDays;
    return closes[(closes.length - 1 - ago).clamp(0, closes.length - 1)];
  }

  @override
  List<Object?> get props => [
    id,
    name,
    color,
    category,
    about,
    supply,
    maxSupply,
    closes,
  ];
}

/// Market mood from 0 (fear) to 100 (greed): the share of rising coins and
/// how far they sit above their 30-day average, equally weighted.
int marketMood(Iterable<Coin> coins, double Function(Coin coin) priceOf) {
  if (coins.isEmpty) return 50;
  var rising = 0;
  var stretch = 0.0;
  for (final c in coins) {
    final price = priceOf(c);
    if (c.changeOver(ChartRange.week, price) > 0) rising++;
    final month = c.range(ChartRange.month);
    final average = month.reduce((a, b) => a + b) / month.length;
    stretch += ((price / average - 1) / 0.15).clamp(-1.0, 1.0);
  }
  final breadth = rising / coins.length;
  final momentum = (stretch / coins.length + 1) / 2;
  return ((breadth + momentum) * 50).round();
}

String moodLabel(int mood) => switch (mood) {
  < 25 => 'Extreme fear',
  < 45 => 'Fear',
  <= 55 => 'Neutral',
  <= 75 => 'Greed',
  _ => 'Extreme greed',
};
