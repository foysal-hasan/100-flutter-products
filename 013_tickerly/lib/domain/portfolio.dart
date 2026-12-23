import 'package:tickerly/core/core.dart';

import 'market.dart';
import 'money.dart';
import 'order.dart';

class Position extends Equatable {
  const Position({
    required this.symbol,
    required this.shares,
    required this.averageCost,
    required this.openedAt,
  });

  final String symbol;
  final int shares;
  final double averageCost;
  final DateTime openedAt;

  double get cost => cents(shares * averageCost);
  double profitAt(double price) => cents(shares * (price - averageCost));
  double returnAt(double price) =>
      averageCost == 0 ? 0 : price / averageCost - 1;

  @override
  List<Object?> get props => [symbol, shares, averageCost, openedAt];
}

/// Result of selling shares.
class ClosedTrade extends Equatable {
  const ClosedTrade({
    required this.order,
    required this.averageCost,
    required this.heldSince,
  });

  final Order order;
  final double averageCost;
  final DateTime heldSince;

  double get profit => cents(order.shares * (order.price! - averageCost));
  double get returnRate =>
      averageCost == 0 ? 0 : order.price! / averageCost - 1;
  int get daysHeld => order.closedAt!.difference(heldSince).inDays;

  @override
  List<Object?> get props => [order, averageCost, heldSince];
}

class DividendPayment extends Equatable {
  const DividendPayment({
    required this.symbol,
    required this.date,
    required this.shares,
    required this.perShare,
  });

  final String symbol;
  final DateTime date;
  final int shares;
  final double perShare;

  double get total => cents(shares * perShare);

  @override
  List<Object?> get props => [symbol, date, shares, perShare];
}

/// Cash, positions and results, replayed from filled orders and dividends.
class Portfolio extends Equatable {
  const Portfolio({
    required this.startingCash,
    required this.cash,
    this.positions = const [],
    this.trades = const [],
    this.dividends = const [],
    this.openOrders = const [],
  });

  /// Orders filled after [until] are ignored.
  factory Portfolio.replay(
    Iterable<Order> orders, {
    required double startingCash,
    Iterable<Stock> stocks = const [],
    DateTime? until,
  }) {
    bool counts(DateTime d) => until == null || !d.isAfter(until);
    final events = <(DateTime, void Function(_Replay r))>[
      for (final o in orders)
        if (o.isFilled && counts(o.closedAt!)) (o.closedAt!, (r) => r.fill(o)),
      for (final s in stocks)
        for (final d in s.dividends)
          if (counts(d.exDate)) (d.exDate, (r) => r.pay(s.id, d)),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    final replay = _Replay(startingCash);
    for (final (_, apply) in events) {
      apply(replay);
    }
    return Portfolio(
      startingCash: startingCash,
      cash: replay.cash,
      positions: replay.positions.values.toList(),
      trades: replay.trades,
      dividends: replay.dividends,
      openOrders: [
        for (final o in orders)
          if (o.isOpen) o,
      ],
    );
  }

  final double startingCash;
  final double cash;
  final List<Position> positions;

  /// Sells, oldest first.
  final List<ClosedTrade> trades;
  final List<DividendPayment> dividends;
  final List<Order> openOrders;

  /// Cash held back for open buy orders.
  double get reservedCash => cents(
    openOrders.where((o) => o.isBuy).fold<double>(0, (s, o) => s + o.total),
  );

  double get buyingPower => cents(cash - reservedCash);

  double get realisedProfit =>
      cents(trades.fold<double>(0, (s, t) => s + t.profit));

  double get dividendIncome =>
      cents(dividends.fold<double>(0, (s, d) => s + d.total));

  Position? positionOf(String symbol) =>
      positions.where((p) => p.symbol == symbol).firstOrNull;

  int sharesOf(String symbol) => positionOf(symbol)?.shares ?? 0;

  /// Shares not promised to open sell orders.
  int availableSharesOf(String symbol) =>
      sharesOf(symbol) -
      openOrders
          .where((o) => o.symbol == symbol && !o.isBuy)
          .fold(0, (s, o) => s + o.shares);

  double valueWith(double Function(String symbol) priceOf) => cents(
    cash +
        positions.fold<double>(0, (s, p) => s + p.shares * priceOf(p.symbol)),
  );

  /// Returns a user-facing problem, or null when the order can be placed.
  String? check({
    required OrderSide side,
    required String symbol,
    required int shares,
    required double price,
  }) {
    if (shares <= 0) return 'Enter at least one share';
    if (price <= 0) return 'Enter a price above zero';
    if (side == OrderSide.buy && cents(shares * price) > buyingPower) {
      final most = buyingPower ~/ price;
      return most <= 0
          ? 'Not enough buying power'
          : 'Your buying power covers $most shares';
    }
    if (side == OrderSide.sell && shares > availableSharesOf(symbol)) {
      final free = availableSharesOf(symbol);
      return free == sharesOf(symbol)
          ? 'You own $free shares'
          : 'Only $free shares are free, the rest is in open orders';
    }
    return null;
  }

  @override
  List<Object?> get props => [
    startingCash,
    cash,
    positions,
    trades,
    dividends,
    openOrders,
  ];
}

class _Replay {
  _Replay(this.cash);

  double cash;
  final positions = <String, Position>{};
  final trades = <ClosedTrade>[];
  final dividends = <DividendPayment>[];

  void fill(Order order) {
    final held = positions[order.symbol];
    final shares = held?.shares ?? 0;
    if (order.isBuy) {
      cash = cents(cash - order.total);
      final total = shares + order.shares;
      positions[order.symbol] = Position(
        symbol: order.symbol,
        shares: total,
        averageCost: (shares * (held?.averageCost ?? 0) + order.total) / total,
        openedAt: held?.openedAt ?? order.closedAt!,
      );
      return;
    }
    cash = cents(cash + order.total);
    if (held == null) return;
    trades.add(
      ClosedTrade(
        order: order,
        averageCost: held.averageCost,
        heldSince: held.openedAt,
      ),
    );
    final left = shares - order.shares;
    if (left <= 0) {
      positions.remove(order.symbol);
    } else {
      positions[order.symbol] = Position(
        symbol: order.symbol,
        shares: left,
        averageCost: held.averageCost,
        openedAt: held.openedAt,
      );
    }
  }

  void pay(String symbol, Dividend dividend) {
    final shares = positions[symbol]?.shares ?? 0;
    if (shares == 0) return;
    final payment = DividendPayment(
      symbol: symbol,
      date: dividend.exDate,
      shares: shares,
      perShare: dividend.amount,
    );
    dividends.add(payment);
    cash = cents(cash + payment.total);
  }
}
