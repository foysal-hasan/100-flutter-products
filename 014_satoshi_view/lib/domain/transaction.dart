import 'package:satoshi_view/core/core.dart';

enum TxType {
  buy('Buy', 'Bought'),
  sell('Sell', 'Sold'),
  reward('Reward', 'Earned'),
  spend('Spend', 'Spent'),
  transfer('Transfer', 'Moved');

  const TxType(this.label, this.past);

  final String label;
  final String past;

  bool get isIncoming => this == buy || this == reward;

  /// Sales and purchases of goods both dispose of coins.
  bool get isDisposal => this == sell || this == spend;
}

/// One entry of the coin ledger. Values are in USD.
class CoinTx extends Entity {
  const CoinTx({
    required this.id,
    required this.type,
    required this.coinId,
    required this.walletId,
    required this.amount,
    required this.price,
    required this.date,
    this.fee = 0,
    this.toWalletId,
    this.networkFee = 0,
    this.note = '',
    this.planId,
  });

  @override
  final String id;
  final TxType type;
  final String coinId;

  /// Wallet the coins enter or leave.
  final String walletId;

  /// Always positive.
  final double amount;

  /// USD per coin at the time.
  final double price;
  final DateTime date;

  /// Trading fee in USD.
  final double fee;

  /// Destination of a transfer.
  final String? toWalletId;

  /// Coins lost on the way of a transfer.
  final double networkFee;
  final String note;

  /// Savings plan this purchase belongs to.
  final String? planId;

  double get value => amount * price;

  @override
  List<Object?> get props => [
    id,
    type,
    coinId,
    walletId,
    amount,
    price,
    date,
    fee,
    toWalletId,
    networkFee,
    note,
    planId,
  ];
}

enum WalletKind {
  exchange('Exchange'),
  hot('Hot wallet'),
  cold('Cold storage');

  const WalletKind(this.label);

  final String label;
}

/// A place that holds coins.
class CoinWallet extends Entity {
  const CoinWallet({required this.id, required this.name, required this.kind});

  @override
  final String id;
  final String name;
  final WalletKind kind;

  @override
  List<Object?> get props => [id, name, kind];
}
