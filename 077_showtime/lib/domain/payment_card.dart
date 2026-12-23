import 'package:showtime/core/core.dart';

/// Saved card. Only the last four digits are ever stored.
class PaymentCard extends Entity {
  const PaymentCard({
    required this.id,
    required this.nickname,
    required this.lastFour,
    required this.expiryMonth,
    required this.expiryYear,
    this.isDefault = false,
  });

  @override
  final String id;
  final String nickname;
  final String lastFour;
  final int expiryMonth;
  final int expiryYear;
  final bool isDefault;

  String get label => '$nickname ending $lastFour';

  /// Cards are valid through the last day of their expiry month.
  bool isExpired(DateTime now) =>
      !DateTime(expiryYear, expiryMonth + 1).isAfter(now);

  PaymentCard copyWith({String? nickname, bool? isDefault}) => PaymentCard(
    id: id,
    nickname: nickname ?? this.nickname,
    lastFour: lastFour,
    expiryMonth: expiryMonth,
    expiryYear: expiryYear,
    isDefault: isDefault ?? this.isDefault,
  );

  @override
  List<Object?> get props => [
    id,
    nickname,
    lastFour,
    expiryMonth,
    expiryYear,
    isDefault,
  ];
}

abstract final class CardRules {
  /// Luhn checksum over 13 to 19 digits.
  static String? number(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\s'), '');
    if (!RegExp(r'^\d{13,19}$').hasMatch(digits)) {
      return 'Enter the full card number';
    }
    var sum = 0;
    for (var i = 0; i < digits.length; i++) {
      var digit = int.parse(digits[digits.length - 1 - i]);
      if (i.isOdd) {
        digit *= 2;
        if (digit > 9) digit -= 9;
      }
      sum += digit;
    }
    return sum % 10 == 0 ? null : 'Check the card number';
  }

  /// Parses `MM/YY`, or returns null when malformed.
  static ({int month, int year})? parseExpiry(String? value) {
    final match = RegExp(
      r'^(0[1-9]|1[0-2])/(\d{2})$',
    ).firstMatch(value?.trim() ?? '');
    return match == null
        ? null
        : (month: int.parse(match[1]!), year: 2000 + int.parse(match[2]!));
  }

  static String? expiry(String? value, DateTime now) {
    final parsed = parseExpiry(value);
    if (parsed == null) return 'Use MM/YY';
    return DateTime(parsed.year, parsed.month + 1).isAfter(now)
        ? null
        : 'This card has expired';
  }
}
