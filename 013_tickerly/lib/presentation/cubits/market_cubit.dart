import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:tickerly/core/core.dart';

import '../../domain/market.dart';
import 'preferences_cubit.dart';

/// All stocks at their current price. Simulates trading by nudging prices
/// every few seconds; swap the timer for a price stream to go live.
class MarketCubit extends Cubit<Map<String, Stock>> {
  MarketCubit({
    required CollectionCubit<Stock> stocks,
    required PreferencesCubit preferences,
    required AppServices services,
  }) : _services = services,
       _preferences = preferences,
       super(const {}) {
    _stocks = stocks.stream.listen((s) => _load(s.items));
    _load(stocks.items);
    _timer = Timer.periodic(interval, (_) {
      if (_preferences.state.livePrices) tick();
    });
  }

  static const interval = Duration(seconds: 3);

  final AppServices _services;
  final PreferencesCubit _preferences;
  final _random = Random(7);
  late final StreamSubscription<void> _stocks;
  late final Timer _timer;

  String get _key => '${_services.namespace}.quotes';

  void _load(List<Stock> stocks) {
    final saved = _services.preferences.getString(_key);
    final quotes = saved == null
        ? const <String, dynamic>{}
        : jsonDecode(saved) as Map<String, dynamic>;
    emit({
      for (final s in stocks)
        s.id: switch (quotes[s.id]) {
          final num price => s.at(price.toDouble()),
          _ => s,
        },
    });
  }

  void tick() {
    if (state.isEmpty) return;
    final next = {
      for (final s in state.values)
        s.id: s.at(
          max(
            0.01,
            (s.price * (1 + (_random.nextDouble() - 0.5) * 0.004) * 100)
                    .round() /
                100,
          ),
        ),
    };
    _services.preferences.setString(
      _key,
      jsonEncode({for (final s in next.values) s.id: s.price}),
    );
    emit(next);
  }

  @override
  Future<void> close() {
    _timer.cancel();
    _stocks.cancel();
    return super.close();
  }
}
