import 'package:parkspot/core/core.dart';

enum WalletEntryKind {
  topUp('Top-up'),
  parking('Parking'),
  booking('Booking'),
  pass('Monthly pass'),
  refund('Refund');

  const WalletEntryKind(this.label);

  final String label;
}

/// One movement of the prepaid balance. Negative amounts are payments.
class WalletEntry extends Entity {
  const WalletEntry({
    required this.id,
    required this.kind,
    required this.amountCents,
    required this.at,
    required this.detail,
    this.referenceId,
  });

  @override
  final String id;
  final WalletEntryKind kind;
  final int amountCents;
  final DateTime at;
  final String detail;

  /// Session or booking that caused the entry.
  final String? referenceId;

  @override
  List<Object?> get props => [id, kind, amountCents, at, detail, referenceId];
}

int walletBalance(Iterable<WalletEntry> entries) =>
    entries.fold(0, (sum, entry) => sum + entry.amountCents);

class PaymentCard extends Entity {
  const PaymentCard({
    required this.id,
    required this.holder,
    required this.last4,
    required this.expiryMonth,
    required this.expiryYear,
    this.isDefault = false,
  });

  @override
  final String id;
  final String holder;

  /// Only the last digits are kept.
  final String last4;
  final int expiryMonth;
  final int expiryYear;
  final bool isDefault;

  String get label => 'Card ending $last4';

  String get expiry =>
      '${expiryMonth.toString().padLeft(2, '0')}/${expiryYear % 100}';

  /// Cards work through the last day of their expiry month.
  bool isExpiredAt(DateTime now) =>
      !now.isBefore(DateTime(expiryYear, expiryMonth + 1));

  PaymentCard asDefault(bool isDefault) => PaymentCard(
    id: id,
    holder: holder,
    last4: last4,
    expiryMonth: expiryMonth,
    expiryYear: expiryYear,
    isDefault: isDefault,
  );

  @override
  List<Object?> get props => [
    id,
    holder,
    last4,
    expiryMonth,
    expiryYear,
    isDefault,
  ];
}

/// Luhn checksum over 13 to 19 digits.
bool isCardNumber(String input) {
  final digits = input.replaceAll(RegExp(r'[\s-]'), '');
  if (!RegExp(r'^\d{13,19}$').hasMatch(digits)) return false;
  var sum = 0;
  for (var i = 0; i < digits.length; i++) {
    var digit = int.parse(digits[digits.length - 1 - i]);
    if (i.isOdd) {
      digit *= 2;
      if (digit > 9) digit -= 9;
    }
    sum += digit;
  }
  return sum % 10 == 0;
}

/// Parses `MM/YY`, or returns null when malformed.
({int month, int year})? parseExpiry(String input) {
  final match = RegExp(r'^(\d{2})\s*/\s*(\d{2})$').firstMatch(input.trim());
  if (match == null) return null;
  final month = int.parse(match.group(1)!);
  if (month < 1 || month > 12) return null;
  return (month: month, year: 2000 + int.parse(match.group(2)!));
}

/// Unlimited parking at one car park for one vehicle.
class ParkingPass extends Entity {
  const ParkingPass({
    required this.id,
    required this.lotId,
    required this.lotName,
    required this.plate,
    required this.from,
    required this.until,
    required this.priceCents,
  });

  @override
  final String id;
  final String lotId;
  final String lotName;
  final String plate;
  final DateTime from;

  /// First instant the pass no longer covers.
  final DateTime until;
  final int priceCents;

  bool isActiveAt(DateTime now) => !now.isBefore(from) && now.isBefore(until);

  bool covers({
    required String lotId,
    required String plate,
    required DateTime at,
  }) => this.lotId == lotId && this.plate == plate && isActiveAt(at);

  @override
  List<Object?> get props => [
    id,
    lotId,
    lotName,
    plate,
    from,
    until,
    priceCents,
  ];
}

/// One calendar month later. The day is clamped, so 31 January gives the last
/// day of February.
DateTime addMonth(DateTime from) {
  final lastDay = DateTime(from.year, from.month + 2, 0).day;
  return DateTime(
    from.year,
    from.month + 1,
    from.day > lastDay ? lastDay : from.day,
    from.hour,
    from.minute,
  );
}
