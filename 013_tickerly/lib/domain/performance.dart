import 'market.dart';
import 'money.dart';
import 'order.dart';
import 'portfolio.dart';

/// Account value at the end of each session in [range], oldest first.
List<double> equityCurve({
  required List<Order> orders,
  required List<Stock> stocks,
  required double startingCash,
  required ChartRange range,
}) {
  if (stocks.isEmpty) return const [];
  final bySymbol = {for (final s in stocks) s.id: s};
  return [
    for (final (i, session) in stocks.first.range(range).indexed)
      () {
        final isLast = i == stocks.first.range(range).length - 1;
        final day = session.date;
        final endOfDay = DateTime(day.year, day.month, day.day, 23, 59, 59);
        return Portfolio.replay(
          orders,
          startingCash: startingCash,
          stocks: stocks,
          until: isLast ? null : endOfDay,
        ).valueWith((id) => bySymbol[id]?.closeOn(endOfDay) ?? 0);
      }(),
  ];
}

/// Quality of the user's closed trades.
class TradeStats {
  const TradeStats(this.trades);

  final List<ClosedTrade> trades;

  int get wins => trades.where((t) => t.profit > 0).length;
  double get winRate => trades.isEmpty ? 0 : wins / trades.length;

  double get averageWin => _average(trades.where((t) => t.profit > 0));
  double get averageLoss => _average(trades.where((t) => t.profit < 0));

  ClosedTrade? get best => trades.isEmpty
      ? null
      : trades.reduce((a, b) => b.profit > a.profit ? b : a);
  ClosedTrade? get worst => trades.isEmpty
      ? null
      : trades.reduce((a, b) => b.profit < a.profit ? b : a);

  static double _average(Iterable<ClosedTrade> trades) => trades.isEmpty
      ? 0
      : cents(trades.fold<double>(0, (s, t) => s + t.profit) / trades.length);
}

/// Deepest fall from a peak, as a positive ratio.
double maxDrawdown(List<double> curve) {
  var peak = 0.0;
  var worst = 0.0;
  for (final v in curve) {
    if (v > peak) peak = v;
    final fall = peak == 0 ? 0.0 : 1 - v / peak;
    if (fall > worst) worst = fall;
  }
  return worst;
}

/// Value per sector, largest first.
List<MapEntry<String, double>> sectorAllocation(
  Portfolio portfolio,
  Map<String, Stock> stocks,
) {
  final totals = <String, double>{};
  for (final p in portfolio.positions) {
    final stock = stocks[p.symbol];
    if (stock == null) continue;
    totals[stock.sector] = (totals[stock.sector] ?? 0) + p.shares * stock.price;
  }
  return totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
}
