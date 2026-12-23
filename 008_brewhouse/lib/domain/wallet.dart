import 'package:brewhouse/core/core.dart' show Entity;

enum WalletKind {
  topUp('Top-up'),
  bonus('Top-up bonus'),
  purchase('Order'),
  refund('Refund'),
  giftSent('Gift sent'),
  giftReceived('Gift received'),
  pass('Coffee pass');

  const WalletKind(this.label);

  final String label;
}

/// One movement on the prepaid Brew card.
class WalletEntry extends Entity {
  const WalletEntry({
    required this.id,
    required this.kind,
    required this.amount,
    required this.at,
    required this.detail,
    this.orderId,
  });

  @override
  final String id;
  final WalletKind kind;

  /// Signed cents.
  final int amount;
  final DateTime at;
  final String detail;
  final String? orderId;

  @override
  List<Object?> get props => [id, kind, amount, at, detail, orderId];
}

abstract final class Wallet {
  static const topUpChoices = [1000, 2500, 5000, 10000];
  static const minTopUp = 500;
  static const maxBalance = 50000;

  static int balance(Iterable<WalletEntry> entries) =>
      entries.fold(0, (sum, e) => sum + e.amount);

  /// Larger top-ups earn credit: \$3 from \$50 and \$8 from \$100.
  static int bonusFor(int amount) => amount >= 10000
      ? 800
      : amount >= 5000
      ? 300
      : 0;

  /// Why [amount] cannot be added, or null when it can.
  static String? topUpProblem(int amount, int balance) {
    if (amount < minTopUp) return r'The minimum is $5';
    if (balance + amount + bonusFor(amount) > maxBalance) {
      return r'The card can hold up to $500';
    }
    return null;
  }
}
