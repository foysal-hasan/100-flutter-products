import 'package:vaultbank/core/core.dart';

import 'money.dart';
import 'transaction.dart';

class BankCard extends Entity {
  const BankCard({
    required this.id,
    required this.label,
    required this.number,
    required this.expiry,
    required this.accountId,
    required this.monthlyLimit,
    required this.color,
    this.isVirtual = false,
    this.isFrozen = false,
    this.isCancelled = false,
    this.allowsOnline = true,
    this.allowsContactless = true,
    this.allowsCash = true,
  });

  @override
  final String id;
  final String label;
  final String number;

  /// Last day the card works.
  final DateTime expiry;
  final String accountId;
  final double monthlyLimit;
  final int color;
  final bool isVirtual;
  final bool isFrozen;

  /// Reported lost or closed. Cannot be undone.
  final bool isCancelled;
  final bool allowsOnline;
  final bool allowsContactless;
  final bool allowsCash;

  String get last4 => number.substring(number.length - 4);

  bool isExpired(DateTime now) => now.isAfter(expiry);

  bool expiresSoon(DateTime now) =>
      !isExpired(now) && expiry.difference(now).inDays <= 60;

  /// Purchases paid with this card in the month of [now], net of refunds.
  double spentIn(Iterable<BankTransaction> items, DateTime now) {
    final total = -sumCents([
      for (final t in items)
        if (t.cardId == id && t.isInMonth(now)) t.amount,
    ]);
    return total < 0 ? 0 : total;
  }

  BankCard copyWith({
    String? label,
    double? monthlyLimit,
    bool? isFrozen,
    bool? isCancelled,
    bool? allowsOnline,
    bool? allowsContactless,
    bool? allowsCash,
  }) => BankCard(
    id: id,
    label: label ?? this.label,
    number: number,
    expiry: expiry,
    accountId: accountId,
    monthlyLimit: monthlyLimit ?? this.monthlyLimit,
    color: color,
    isVirtual: isVirtual,
    isFrozen: isFrozen ?? this.isFrozen,
    isCancelled: isCancelled ?? this.isCancelled,
    allowsOnline: allowsOnline ?? this.allowsOnline,
    allowsContactless: allowsContactless ?? this.allowsContactless,
    allowsCash: allowsCash ?? this.allowsCash,
  );

  /// The card that replaces this one after a loss, with the same settings.
  BankCard replacement({
    required String id,
    required String number,
    required DateTime now,
  }) => BankCard(
    id: id,
    label: label,
    number: number,
    expiry: DateTime(now.year + 4, now.month + 1, 0),
    accountId: accountId,
    monthlyLimit: monthlyLimit,
    color: color,
    isVirtual: isVirtual,
    allowsOnline: allowsOnline,
    allowsContactless: allowsContactless,
    allowsCash: allowsCash,
  );

  @override
  List<Object?> get props => [
    id,
    label,
    number,
    expiry,
    accountId,
    monthlyLimit,
    color,
    isVirtual,
    isFrozen,
    isCancelled,
    allowsOnline,
    allowsContactless,
    allowsCash,
  ];
}
