import 'package:tickerly/core/core.dart';

import '../domain/market.dart';
import '../domain/order.dart';
import '../domain/portfolio.dart';
import '../domain/watchlist.dart';
import 'cubits/market_cubit.dart';
import 'cubits/preferences_cubit.dart';
import 'cubits/trading_cubit.dart';

extension MarketContext on BuildContext {
  /// Stocks by symbol at live prices.
  Map<String, Stock> watchMarket() => watch<MarketCubit>().state;
  Portfolio watchPortfolio() => watch<TradingCubit>().state;
  Preferences watchPreferences() => watch<PreferencesCubit>().state;
  List<Order> watchOrders() => watch<CollectionCubit<Order>>().items;
  List<Watchlist> watchLists() => watch<CollectionCubit<Watchlist>>().items;
  List<PriceAlert> watchAlerts() => watch<CollectionCubit<PriceAlert>>().items;

  /// Snack bar offering to revert the last action. Survives closing the page.
  void undoable(String message, VoidCallback onUndo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            persist: false,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(label: 'Undo', onPressed: onUndo),
          ),
        );
}

extension PreferencesContext on BuildContext {
  Preferences readPreferences() => read<PreferencesCubit>().state;
}
