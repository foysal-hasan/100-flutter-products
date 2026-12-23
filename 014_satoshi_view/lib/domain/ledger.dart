import 'transaction.dart';

/// Which lot a sale uses up first.
enum CostMethod {
  fifo('First in, first out', 'Oldest coins are sold first.'),
  lifo('Last in, first out', 'Newest coins are sold first.'),
  hifo('Highest cost first', 'Expensive coins are sold first.');

  const CostMethod(this.label, this.help);

  final String label;
  final String help;
}

/// Coins bought together at one price.
class Lot {
  Lot({required this.acquired, required this.amount, required this.unitCost});

  final DateTime acquired;
  double amount;

  /// USD per coin, including the purchase fee.
  final double unitCost;

  double get cost => amount * unitCost;
}

/// Part of a sale matched to one lot.
class Disposal {
  const Disposal({
    required this.txId,
    required this.coinId,
    required this.amount,
    required this.acquired,
    required this.disposed,
    required this.cost,
    required this.proceeds,
  });

  final String txId;
  final String coinId;
  final double amount;
  final DateTime acquired;
  final DateTime disposed;
  final double cost;
  final double proceeds;

  double get gain => proceeds - cost;

  /// Held for at least one full year.
  bool get isLongTerm => !disposed.isBefore(
    DateTime(acquired.year + 1, acquired.month, acquired.day),
  );
}

class Position {
  Position(this.coinId);

  final String coinId;
  final List<Lot> lots = [];

  double get amount => lots.fold(0, (s, l) => s + l.amount);
  double get cost => lots.fold(0, (s, l) => s + l.cost);
  double get averageCost => amount <= 0 ? 0 : cost / amount;
  double valueAt(double price) => amount * price;
  double profitAt(double price) => valueAt(price) - cost;
  double returnAt(double price) =>
      averageCost <= 0 ? 0 : price / averageCost - 1;
}

/// Positions, wallet balances and gains, replayed from the transactions.
class Ledger {
  Ledger._(this.method);

  factory Ledger.replay(
    Iterable<CoinTx> transactions, {
    CostMethod method = CostMethod.fifo,
    DateTime? until,
  }) {
    final ledger = Ledger._(method);
    final ordered = [
      for (final t in transactions)
        if (until == null || !t.date.isAfter(until)) t,
    ];
    // Purchases of the same moment come before sales that need them.
    ordered.sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      return byDate != 0
          ? byDate
          : (a.type.isIncoming ? 0 : 1) - (b.type.isIncoming ? 0 : 1);
    });
    ordered.forEach(ledger._apply);
    ledger._positions.removeWhere((_, p) => p.amount <= dust);
    return ledger;
  }

  /// Amounts below this are rounding noise.
  static const dust = 1e-9;

  final CostMethod method;
  final Map<String, Position> _positions = {};
  final Map<String, Map<String, double>> _balances = {};
  final List<Disposal> disposals = [];

  /// Value of rewards when they arrived, with their date.
  final List<(DateTime, double)> income = [];
  double tradingFees = 0;
  double networkFees = 0;

  /// First transaction that took out more than was there.
  CoinTx? overdrawnBy;

  List<Position> get positions => _positions.values.toList();
  Position? position(String coinId) => _positions[coinId];
  double amountOf(String coinId) => _positions[coinId]?.amount ?? 0;

  double balance(String walletId, String coinId) {
    final value = _balances[walletId]?[coinId] ?? 0;
    return value.abs() <= dust ? 0 : value;
  }

  /// Coins in [walletId] with a balance.
  Map<String, double> balancesOf(String walletId) => {
    for (final MapEntry(:key, :value) in (_balances[walletId] ?? {}).entries)
      if (value > dust) key: value,
  };

  double get cost => positions.fold(0, (s, p) => s + p.cost);
  double get realisedGain => disposals.fold(0, (s, d) => s + d.gain);

  double valueWith(double Function(String coinId) priceOf) =>
      positions.fold(0, (s, p) => s + p.valueAt(priceOf(p.coinId)));

  void _move(CoinTx t, String walletId, double change) {
    final wallet = _balances.putIfAbsent(walletId, () => {});
    final next = (wallet[t.coinId] ?? 0) + change;
    if (next < -dust) overdrawnBy ??= t;
    wallet[t.coinId] = next;
  }

  void _apply(CoinTx t) {
    final position = _positions.putIfAbsent(t.coinId, () => Position(t.coinId));
    tradingFees += t.fee;
    switch (t.type) {
      case TxType.buy || TxType.reward:
        _move(t, t.walletId, t.amount);
        position.lots.add(
          Lot(
            acquired: t.date,
            amount: t.amount,
            unitCost: (t.value + t.fee) / t.amount,
          ),
        );
        if (t.type == TxType.reward) income.add((t.date, t.value));
      case TxType.sell || TxType.spend:
        _move(t, t.walletId, -t.amount);
        final perCoin = (t.value - t.fee) / t.amount;
        for (final (lot, amount) in _take(position, t.amount)) {
          disposals.add(
            Disposal(
              txId: t.id,
              coinId: t.coinId,
              amount: amount,
              acquired: lot.acquired,
              disposed: t.date,
              cost: amount * lot.unitCost,
              proceeds: amount * perCoin,
            ),
          );
        }
      case TxType.transfer:
        _move(t, t.walletId, -t.amount);
        _move(t, t.toWalletId!, t.amount - t.networkFee);
        // The network keeps these coins; their cost is a fee, not a loss.
        for (final (lot, amount) in _take(position, t.networkFee)) {
          networkFees += amount * lot.unitCost;
        }
    }
  }

  /// Removes [amount] from the lots in the order of [method].
  Iterable<(Lot, double)> _take(Position position, double amount) {
    final taken = <(Lot, double)>[];
    var missing = amount;
    while (missing > dust && position.lots.isNotEmpty) {
      final lot = switch (method) {
        CostMethod.fifo => position.lots.first,
        CostMethod.lifo => position.lots.last,
        CostMethod.hifo => position.lots.reduce(
          (a, b) => b.unitCost > a.unitCost ? b : a,
        ),
      };
      final part = lot.amount <= missing ? lot.amount : missing;
      taken.add((lot, part));
      lot.amount -= part;
      missing -= part;
      if (lot.amount <= dust) position.lots.remove(lot);
    }
    return taken;
  }
}

/// Why [next] cannot be the history, or null when it adds up. Also catches
/// edits and deletions that leave a later sale without coins.
String? ledgerProblem(Iterable<CoinTx> next) {
  final t = Ledger.replay(next).overdrawnBy;
  if (t == null) return null;
  return 'The wallet would hold less ${t.coinId} than you '
      '${t.type.past.toLowerCase()} on ${t.date.day}/${t.date.month}/'
      '${t.date.year}';
}
