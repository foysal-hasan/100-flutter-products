import 'package:satoshi_view/core/core.dart';

import '../domain/coin.dart';
import '../domain/currency.dart';
import '../domain/ledger.dart';
import '../domain/transaction.dart';
import 'cubits/preferences_cubit.dart';
import 'cubits/price_feed_cubit.dart';

/// Coins, live prices and formatting in one snapshot.
class Market {
  const Market(this.coins, this.prices, this.money);

  final List<Coin> coins;
  final Map<String, double> prices;
  final MoneyFormat money;

  Coin? coin(String? id) => coins.where((c) => c.id == id).firstOrNull;
  double price(String id) => prices[id] ?? coin(id)?.lastClose ?? 0;
}

extension PortfolioContext on BuildContext {
  Preferences watchPreferences() => watch<PreferencesCubit>().state;

  Market watchMarket() {
    final prices = watch<PriceFeedCubit>().state;
    return Market(
      watch<CollectionCubit<Coin>>().items,
      prices,
      MoneyFormat(
        currency: watchPreferences().currency,
        bitcoinPrice: prices['BTC'] ?? 0,
      ),
    );
  }

  List<CoinTx> watchTransactions() => watch<CollectionCubit<CoinTx>>().items;
  List<CoinWallet> watchWallets() => watch<CollectionCubit<CoinWallet>>().items;

  Ledger watchLedger() =>
      Ledger.replay(watchTransactions(), method: watchPreferences().method);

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

/// Portfolio worth at the end of each day of [range], ending with now.
List<double> portfolioCurve({
  required List<CoinTx> transactions,
  required Market market,
  required ChartRange range,
  required DateTime now,
}) => [
  for (var ago = range.days - 1; ago > 0; ago--)
    () {
      final day = DateTime(now.year, now.month, now.day - ago, 23, 59, 59);
      return Ledger.replay(
        transactions,
        until: day,
      ).valueWith((id) => market.coin(id)?.priceOn(day, now) ?? 0);
    }(),
  Ledger.replay(transactions).valueWith(market.price),
];
