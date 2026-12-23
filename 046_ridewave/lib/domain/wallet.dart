import 'package:ridewave/core/core.dart';

import 'pricing.dart';

enum PaymentKind { card, wavecash, cash }

class PaymentMethod extends Entity {
  const PaymentMethod({
    required this.id,
    required this.kind,
    this.brand = '',
    this.last4 = '',
    this.expiryMonth = 0,
    this.expiryYear = 0,
    this.isDefault = false,
  });

  @override
  final String id;
  final PaymentKind kind;
  final String brand;
  final String last4;
  final int expiryMonth;
  final int expiryYear;
  final bool isDefault;

  String get label => switch (kind) {
    PaymentKind.card => '$brand  ••$last4',
    PaymentKind.wavecash => 'WaveCash',
    PaymentKind.cash => 'Cash',
  };

  /// Cards work through the last day of their expiry month.
  bool isExpired(DateTime now) =>
      kind == PaymentKind.card &&
      !now.isBefore(DateTime(expiryYear, expiryMonth + 1));

  PaymentMethod withDefault(bool value) => PaymentMethod(
    id: id,
    kind: kind,
    brand: brand,
    last4: last4,
    expiryMonth: expiryMonth,
    expiryYear: expiryYear,
    isDefault: value,
  );

  @override
  List<Object?> get props => [
    id,
    kind,
    brand,
    last4,
    expiryMonth,
    expiryYear,
    isDefault,
  ];
}

/// One movement of the WaveCash balance. Negative amounts are spending.
class WalletEntry extends Entity {
  const WalletEntry({
    required this.id,
    required this.title,
    required this.cents,
    required this.date,
    this.rideId,
  });

  @override
  final String id;
  final String title;
  final int cents;
  final DateTime date;
  final String? rideId;

  @override
  List<Object?> get props => [id, title, cents, date, rideId];
}

int walletBalance(Iterable<WalletEntry> entries) =>
    entries.fold(0, (sum, e) => sum + e.cents);

abstract final class CardRules {
  static String digits(String input) => input.replaceAll(RegExp(r'\D'), '');

  static String brandOf(String number) => switch (digits(number)) {
    final d when d.startsWith('4') => 'Visa',
    final d when RegExp('^5[1-5]').hasMatch(d) => 'Mastercard',
    final d when RegExp('^3[47]').hasMatch(d) => 'Amex',
    _ => 'Card',
  };

  static String? number(String? input) {
    final d = digits(input ?? '');
    if (d.length < 13 || d.length > 19) return 'Enter the full card number';
    var sum = 0;
    for (var i = 0; i < d.length; i++) {
      var n = int.parse(d[d.length - 1 - i]);
      if (i.isOdd) {
        n *= 2;
        if (n > 9) n -= 9;
      }
      sum += n;
    }
    return sum % 10 == 0 ? null : 'Check the card number';
  }

  /// Parses `MM/YY`; null when malformed.
  static (int month, int year)? parseExpiry(String input) {
    final match = RegExp(r'^(\d{2})\s*/\s*(\d{2})$').firstMatch(input.trim());
    if (match == null) return null;
    final month = int.parse(match.group(1)!);
    if (month < 1 || month > 12) return null;
    return (month, 2000 + int.parse(match.group(2)!));
  }

  static String? expiry(String? input, DateTime now) {
    final parsed = parseExpiry(input ?? '');
    if (parsed == null) return 'Use MM/YY';
    final (month, year) = parsed;
    return now.isBefore(DateTime(year, month + 1)) ? null : 'Card has expired';
  }
}

/// Finds an unclaimed promo by code, or explains why it cannot be used.
({Promo? promo, String? error}) redeem(
  Iterable<Promo> promos,
  String code,
  DateTime now,
) {
  final wanted = code.trim().toUpperCase();
  final promo = promos.where((p) => p.code == wanted).firstOrNull;
  if (promo == null) return (promo: null, error: 'That code does not exist');
  if (promo.claimed) return (promo: null, error: 'You already have this code');
  if (promo.isExpired(now)) {
    return (promo: null, error: 'That code has expired');
  }
  return (promo: promo.copyWith(claimed: true), error: null);
}
