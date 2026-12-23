import 'package:satoshi_view/core/core.dart';

import '../../domain/currency.dart';
import '../../domain/ledger.dart';

class Preferences extends Equatable {
  const Preferences({
    this.currency = DisplayCurrency.usd,
    this.method = CostMethod.fifo,
    this.hideValues = false,
    this.livePrices = true,
    this.favourites = const {'BTC', 'ETH'},
  });

  final DisplayCurrency currency;

  /// Decides which coins a sale uses up, and so the taxable gain.
  final CostMethod method;

  /// Masks amounts of money the user owns.
  final bool hideValues;
  final bool livePrices;

  /// Coins shown first in the market.
  final Set<String> favourites;

  @override
  List<Object?> get props => [
    currency,
    method,
    hideValues,
    livePrices,
    favourites,
  ];
}

class PreferencesCubit extends Cubit<Preferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static Preferences _restore(AppServices s) {
    final p = s.preferences;
    final n = s.namespace;
    return Preferences(
      currency:
          DisplayCurrency.values.asNameMap()[p.getString('$n.currency')] ??
          DisplayCurrency.usd,
      method:
          CostMethod.values.asNameMap()[p.getString('$n.method')] ??
          CostMethod.fifo,
      hideValues: p.getBool('$n.hideValues') ?? false,
      livePrices: p.getBool('$n.livePrices') ?? true,
      favourites:
          p.getStringList('$n.favourites')?.toSet() ?? const {'BTC', 'ETH'},
    );
  }

  void set({
    DisplayCurrency? currency,
    CostMethod? method,
    bool? hideValues,
    bool? livePrices,
    Set<String>? favourites,
  }) {
    final next = Preferences(
      currency: currency ?? state.currency,
      method: method ?? state.method,
      hideValues: hideValues ?? state.hideValues,
      livePrices: livePrices ?? state.livePrices,
      favourites: favourites ?? state.favourites,
    );
    final n = _services.namespace;
    _services.preferences
      ..setString('$n.currency', next.currency.name)
      ..setString('$n.method', next.method.name)
      ..setBool('$n.hideValues', next.hideValues)
      ..setBool('$n.livePrices', next.livePrices)
      ..setStringList('$n.favourites', next.favourites.toList());
    emit(next);
  }

  void toggleFavourite(String coinId) => set(
    favourites: state.favourites.contains(coinId)
        ? ({...state.favourites}..remove(coinId))
        : {...state.favourites, coinId},
  );
}
