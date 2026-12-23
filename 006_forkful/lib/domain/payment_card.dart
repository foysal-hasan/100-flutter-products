import 'package:forkful/core/core.dart' show Entity;

/// A saved card. The full number is never stored.
class PaymentCard extends Entity {
  const PaymentCard({
    required this.id,
    required this.network,
    required this.last4,
    required this.holder,
    required this.expiryMonth,
    required this.expiryYear,
    required this.isDefault,
  });

  @override
  final String id;
  final String network;
  final String last4;
  final String holder;
  final int expiryMonth;
  final int expiryYear;
  final bool isDefault;

  String get label => '$network ending $last4';
  String get expiry =>
      '${'$expiryMonth'.padLeft(2, '0')}/${'${expiryYear % 100}'.padLeft(2, '0')}';

  /// Cards stay valid through the last day of their expiry month.
  bool isExpiredAt(DateTime now) =>
      !now.isBefore(DateTime(expiryYear, expiryMonth + 1));

  PaymentCard copyWith({bool? isDefault}) => PaymentCard(
    id: id,
    network: network,
    last4: last4,
    holder: holder,
    expiryMonth: expiryMonth,
    expiryYear: expiryYear,
    isDefault: isDefault ?? this.isDefault,
  );

  @override
  List<Object?> get props => [
    id,
    network,
    last4,
    holder,
    expiryMonth,
    expiryYear,
    isDefault,
  ];
}

abstract final class CardRules {
  static String digits(String input) => input.replaceAll(RegExp(r'\D'), '');

  static String networkOf(String input) => switch (digits(input)) {
    final d when d.startsWith('4') => 'Visa',
    final d when RegExp('^(5[1-5]|2[2-7])').hasMatch(d) => 'Mastercard',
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

  /// Parses `MM/YY`, or null when malformed.
  static (int, int)? parseExpiry(String? input) {
    final match = RegExp(
      r'^(\d{2})\s*/\s*(\d{2})$',
    ).firstMatch(input?.trim() ?? '');
    if (match == null) return null;
    final month = int.parse(match[1]!);
    if (month < 1 || month > 12) return null;
    return (month, 2000 + int.parse(match[2]!));
  }

  static String? expiry(String? input, DateTime now) {
    final parsed = parseExpiry(input);
    if (parsed == null) return 'Use MM/YY';
    return now.isBefore(DateTime(parsed.$2, parsed.$1 + 1))
        ? null
        : 'Card expired';
  }
}
