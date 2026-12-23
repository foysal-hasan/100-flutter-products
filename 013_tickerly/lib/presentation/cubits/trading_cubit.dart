import 'dart:async';

import 'package:tickerly/core/core.dart';

import '../../domain/market.dart';
import '../../domain/order.dart';
import '../../domain/portfolio.dart';
import '../../domain/watchlist.dart';
import 'market_cubit.dart';
import 'preferences_cubit.dart';

/// Outcome of placing an order: the order, or why it was refused.
typedef OrderResult = ({Order? order, String? problem});

/// Keeps the portfolio in step with the order history, places orders, and
/// executes waiting orders and alerts when the market moves.
class TradingCubit extends Cubit<Portfolio> {
  TradingCubit({
    required this.orders,
    required this.alerts,
    required this.market,
    required this.preferences,
  }) : super(
         Portfolio(
           startingCash: preferences.state.startingCash,
           cash: preferences.state.startingCash,
         ),
       ) {
    _subscriptions = [
      orders.stream.listen((_) => _replay()),
      preferences.stream.listen((_) => _replay()),
      market.stream.listen((_) => _onPrices()),
    ];
    _replay();
  }

  final CollectionCubit<Order> orders;
  final CollectionCubit<PriceAlert> alerts;
  final MarketCubit market;
  final PreferencesCubit preferences;
  late final List<StreamSubscription<void>> _subscriptions;
  int _stockCount = 0;
  bool _executing = false;

  /// Alerts and fills that just happened, for a message on screen.
  final _events = StreamController<String>.broadcast();
  Stream<String> get events => _events.stream;

  void _replay() {
    if (isClosed) return;
    emit(
      Portfolio.replay(
        orders.items,
        startingCash: preferences.state.startingCash,
        stocks: market.state.values,
      ),
    );
  }

  Future<OrderResult> place({
    required Stock stock,
    required OrderSide side,
    required OrderType type,
    required int shares,
    double? triggerPrice,
    bool dayOnly = false,
    String note = '',
  }) async {
    final now = DateTime.now();
    final price = market.state[stock.id]?.price ?? stock.price;
    final problem = state.check(
      side: side,
      symbol: stock.id,
      shares: shares,
      price: type == OrderType.market ? price : triggerPrice ?? 0,
    );
    if (problem != null) return (order: null, problem: problem);
    var order = Order(
      id: newId(),
      symbol: stock.id,
      side: side,
      type: type,
      shares: shares,
      triggerPrice: type == OrderType.market ? null : triggerPrice,
      placedAt: now,
      expiresAt: dayOnly && type != OrderType.market
          ? DateTime(now.year, now.month, now.day, 23, 59, 59)
          : null,
      note: note,
    );
    if (order.triggersAt(price)) order = order.filled(price, now);
    return await orders.add(order)
        ? (order: order, problem: null)
        : (order: null, problem: 'The order could not be sent');
  }

  Future<bool> cancel(Order order) =>
      orders.update(order.closed(OrderStatus.cancelled, DateTime.now()));

  /// Deletes every order and starts again with [cash].
  Future<void> startOver(double cash) async {
    for (final order in [...orders.items]) {
      await orders.remove(order.id);
    }
    preferences.set(startingCash: cash);
  }

  Future<void> _onPrices() async {
    if (market.state.length != _stockCount) {
      _stockCount = market.state.length;
      _replay();
    }
    if (_executing) return;
    _executing = true;
    final now = DateTime.now();
    for (final order in [...orders.items]) {
      final price = market.state[order.symbol]?.price;
      if (!order.isOpen || price == null) continue;
      if (order.hasExpired(now)) {
        await orders.update(
          order.closed(OrderStatus.expired, order.expiresAt!),
        );
      } else if (order.triggersAt(price)) {
        await _execute(order, price, now);
      }
    }
    for (final alert in [...alerts.items]) {
      final price = market.state[alert.symbol]?.price;
      if (price == null || !alert.isHit(price)) continue;
      await alerts.update(alert.triggered(now));
      _events.add('${alert.symbol} reached ${Fmt.money(alert.price)}');
    }
    _executing = false;
  }

  /// A stop order can fill above its trigger, so cover is checked again.
  Future<void> _execute(Order order, double price, DateTime now) async {
    final cost = order.shares * price;
    final isCovered = order.isBuy
        ? cost <= state.buyingPower + order.total
        : order.shares <= state.sharesOf(order.symbol);
    await orders.update(
      isCovered
          ? order.filled(price, now)
          : order.closed(OrderStatus.rejected, now),
    );
    _events.add(
      isCovered
          ? '${order.side == OrderSide.buy ? 'Bought' : 'Sold'} '
                '${order.shares} ${order.symbol} at ${Fmt.money(price)}'
          : 'Order for ${order.symbol} was rejected',
    );
  }

  @override
  Future<void> close() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
    await _events.close();
    return super.close();
  }
}
