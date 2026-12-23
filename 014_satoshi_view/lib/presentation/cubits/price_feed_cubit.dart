import 'dart:async';
import 'dart:math';

import 'package:satoshi_view/core/core.dart';

import '../../domain/coin.dart';
import '../../domain/price_alert.dart';
import 'preferences_cubit.dart';

/// Simulated live prices by symbol, drifting around the last close. Fires
/// price alerts; swap the timer for a price stream to go live.
class PriceFeedCubit extends Cubit<Map<String, double>> {
  PriceFeedCubit({
    required CollectionCubit<Coin> coins,
    required CollectionCubit<PriceAlert> alerts,
    required PreferencesCubit preferences,
  }) : _coins = coins,
       _alerts = alerts,
       super(const {}) {
    _subscriptions = [
      coins.stream.listen((_) => _sync()),
      alerts.stream.listen((_) => _checkAlerts()),
    ];
    _sync();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (preferences.state.livePrices) _tick();
    });
  }

  final CollectionCubit<Coin> _coins;
  final CollectionCubit<PriceAlert> _alerts;
  final _random = Random(3);
  late final List<StreamSubscription<void>> _subscriptions;
  late final Timer _timer;
  bool _checking = false;

  final _fired = StreamController<PriceAlert>.broadcast();

  /// Alerts at the moment they fire.
  Stream<PriceAlert> get fired => _fired.stream;

  void _sync() {
    emit({for (final c in _coins.items) c.id: state[c.id] ?? c.lastClose});
    _checkAlerts();
  }

  void _tick() {
    emit({
      for (final MapEntry(:key, :value) in state.entries)
        key: value * (1 + (_random.nextDouble() - 0.5) * 0.003),
    });
    _checkAlerts();
  }

  Future<void> _checkAlerts() async {
    if (_checking) return;
    _checking = true;
    for (final alert in [..._alerts.items]) {
      final price = state[alert.coinId];
      final coin = _coins.byId(alert.coinId);
      if (price == null || coin == null) continue;
      if (!alert.isReached(price: price, dayChange: coin.dayChange(price))) {
        continue;
      }
      if (await _alerts.update(alert.fired(DateTime.now())) &&
          !_fired.isClosed) {
        _fired.add(alert);
      }
    }
    _checking = false;
  }

  @override
  Future<void> close() async {
    _timer.cancel();
    for (final s in _subscriptions) {
      await s.cancel();
    }
    await _fired.close();
    return super.close();
  }
}
