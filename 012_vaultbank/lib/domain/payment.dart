import 'package:vaultbank/core/core.dart';

import 'account.dart';
import 'money.dart';
import 'transaction.dart';

/// Someone the user pays.
class Payee extends Entity {
  const Payee({
    required this.id,
    required this.name,
    required this.bank,
    required this.number,
    required this.addedAt,
    this.isFavourite = false,
  });

  @override
  final String id;
  final String name;
  final String bank;
  final String number;
  final DateTime addedAt;
  final bool isFavourite;

  String get masked => '$bank ·· ${number.substring(number.length - 4)}';

  Payee copyWith({String? name, String? bank, bool? isFavourite}) => Payee(
    id: id,
    name: name ?? this.name,
    bank: bank ?? this.bank,
    number: number,
    addedAt: addedAt,
    isFavourite: isFavourite ?? this.isFavourite,
  );

  @override
  List<Object?> get props => [id, name, bank, number, addedAt, isFavourite];
}

/// Limits that protect outgoing payments.
abstract final class PaymentPolicy {
  /// Most that can go to a payee added less than [coolingPeriod] ago.
  static const newPayeeCap = 1000.0;
  static const coolingPeriod = Duration(hours: 24);

  /// Paid to other people on the day of [now].
  static double sentOn(Iterable<BankTransaction> items, DateTime now) =>
      -sumCents([
        for (final t in items)
          if (t.payeeId != null && t.isOutgoing && t.date.isSameDay(now))
            t.amount,
      ]);

  /// Why the payment is refused, or null when it is allowed. Moves between
  /// own accounts only need cover.
  static String? problem({
    required Account? from,
    required double? amount,
    required DateTime now,
    String? toAccountId,
    Payee? payee,
    double sentToday = 0,
    double dailyLimit = double.infinity,
  }) {
    if (from == null) return 'Choose an account to pay from';
    if (amount == null || !amount.isFinite || cents(amount) <= 0) {
      return 'Enter an amount above zero';
    }
    if (toAccountId == null && payee == null) return 'Choose who to pay';
    if (from.id == toAccountId) return 'Choose two different accounts';
    if (amount > from.balance) return 'Not enough money in ${from.name}';
    if (payee == null) return null;
    if (cents(sentToday + amount) > dailyLimit) {
      final left = cents(dailyLimit - sentToday);
      return left <= 0
          ? 'You reached today\'s payment limit'
          : 'Only ${Fmt.money(left)} is left of today\'s limit';
    }
    if (now.difference(payee.addedAt) < coolingPeriod && amount > newPayeeCap) {
      return 'New payees can get ${Fmt.money(newPayeeCap, decimals: 0)} at '
          'most in the first 24 hours';
    }
    return null;
  }

  /// A payment of the same amount to the same payee in the last 24 hours.
  static BankTransaction? likelyDuplicate(
    Iterable<BankTransaction> items, {
    required String payeeId,
    required double amount,
    required DateTime now,
  }) => items
      .where(
        (t) =>
            t.payeeId == payeeId &&
            t.amount == -cents(amount) &&
            now.difference(t.date) < const Duration(hours: 24),
      )
      .firstOrNull;
}

/// UK-style account numbers: eight digits.
String? validateAccountNumber(String? value) =>
    RegExp(r'^\d{8}$').hasMatch((value ?? '').replaceAll(' ', ''))
    ? null
    : 'Enter the 8-digit account number';
