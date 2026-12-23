import 'package:satoshi_view/core/network.dart';

import 'transaction.dart';

/// Rows read from pasted CSV, with a message for every line that failed.
class ImportResult {
  const ImportResult(this.transactions, this.errors);

  final List<CoinTx> transactions;
  final List<String> errors;
}

const importHeader = 'date,type,coin,amount,price,fee';

/// Reads `date,type,coin,amount,price,fee` lines. The header is optional and
/// the fee may be missing. Rows that already exist are skipped.
ImportResult parseCsv(
  String text, {
  required Set<String> coins,
  required String walletId,
  required DateTime now,
  Iterable<CoinTx> existing = const [],
}) {
  final transactions = <CoinTx>[];
  final errors = <String>[];
  for (final (i, raw) in text.split(RegExp(r'\r?\n')).indexed) {
    final line = raw.trim();
    if (line.isEmpty || line.toLowerCase().startsWith('date')) continue;
    final cells = line.split(RegExp('[,;]')).map((c) => c.trim()).toList();
    void fail(String reason) => errors.add('Line ${i + 1}: $reason');
    if (cells.length < 5) {
      fail('needs at least five columns');
      continue;
    }
    final date = DateTime.tryParse(cells[0]);
    final type = {
      'buy': TxType.buy,
      'sell': TxType.sell,
      'reward': TxType.reward,
      'spend': TxType.spend,
    }[cells[1].toLowerCase()];
    final coin = cells[2].toUpperCase();
    final amount = double.tryParse(cells[3]);
    final price = double.tryParse(cells[4]);
    final fee = cells.length > 5 && cells[5].isNotEmpty
        ? double.tryParse(cells[5])
        : 0.0;
    if (date == null || date.isAfter(now)) {
      fail('"${cells[0]}" is not a past date like 2026-03-31');
    } else if (type == null) {
      fail('"${cells[1]}" is not buy, sell, reward or spend');
    } else if (!coins.contains(coin)) {
      fail('$coin is not supported');
    } else if (amount == null || amount <= 0 || !amount.isFinite) {
      fail('the amount must be above zero');
    } else if (price == null || price < 0 || !price.isFinite) {
      fail('the price is not a number');
    } else if (fee == null || fee < 0) {
      fail('the fee is not a number');
    } else if ([...existing, ...transactions].any(
      (t) =>
          t.coinId == coin &&
          t.type == type &&
          t.amount == amount &&
          t.date == date,
    )) {
      fail('already recorded');
    } else {
      transactions.add(
        CoinTx(
          id: newId(),
          type: type,
          coinId: coin,
          walletId: walletId,
          amount: amount,
          price: price,
          date: date,
          fee: fee,
          note: 'Imported',
        ),
      );
    }
  }
  return ImportResult(transactions, errors);
}
