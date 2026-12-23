import 'package:vaultbank/core/core.dart';

/// Labels a transaction can carry. Transfers and income are set by the bank.
const spendingCategories = [
  'Food',
  'Transport',
  'Shopping',
  'Bills',
  'Travel',
  'Leisure',
  'Health',
];

class BankTransaction extends Entity {
  const BankTransaction({
    required this.id,
    required this.accountId,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    this.note = '',
    this.cardId,
    this.payeeId,
    this.vaultId,
  });

  @override
  final String id;
  final String accountId;
  final String title;
  final String category;

  /// Negative for money out.
  final double amount;
  final DateTime date;
  final String note;

  /// Card used for a purchase.
  final String? cardId;

  /// Recipient of a payment.
  final String? payeeId;

  /// Vault the money went to or came from.
  final String? vaultId;

  /// Short code to quote to support.
  String get reference {
    // String.hashCode may differ between runs, so fold the code units instead.
    final code = id.codeUnits.fold<int>(
      7,
      (h, c) => (h * 131 + c) & 0x7fffffff,
    );
    return 'VB${code.toRadixString(36).toUpperCase().padLeft(6, '0')}';
  }

  bool get isOutgoing => amount < 0;

  /// Money that left the user's hands, so not a move between own accounts.
  bool get isSpending => isOutgoing && category != 'Transfer';

  bool isInMonth(DateTime month) =>
      date.year == month.year && date.month == month.month;

  bool matches(String query) => '$title $category $note $reference'
      .toLowerCase()
      .contains(query.trim().toLowerCase());

  BankTransaction copyWith({String? category, String? note}) => BankTransaction(
    id: id,
    accountId: accountId,
    title: title,
    category: category ?? this.category,
    amount: amount,
    date: date,
    note: note ?? this.note,
    cardId: cardId,
    payeeId: payeeId,
    vaultId: vaultId,
  );

  @override
  List<Object?> get props => [
    id,
    accountId,
    title,
    category,
    amount,
    date,
    note,
    cardId,
    payeeId,
    vaultId,
  ];
}

enum DisputeReason {
  notMe('I did not make this payment'),
  wrongAmount('The amount is wrong'),
  notReceived('I never got what I paid for'),
  duplicate('I was charged twice');

  const DisputeReason(this.label);

  final String label;
}

/// A problem reported with a card purchase.
class Dispute extends Entity {
  const Dispute({
    required this.id,
    required this.transactionId,
    required this.reason,
    required this.openedAt,
    this.details = '',
    this.isClosed = false,
  });

  /// Days after a purchase in which it can be disputed.
  static const window = 120;

  @override
  final String id;
  final String transactionId;
  final DisputeReason reason;
  final DateTime openedAt;
  final String details;

  /// Decided by the bank or withdrawn by the user.
  final bool isClosed;

  /// Why [t] cannot be disputed, or null when it can.
  static String? problemWith(
    BankTransaction t,
    Iterable<Dispute> disputes,
    DateTime now,
  ) {
    if (!t.isOutgoing || t.cardId == null) {
      return 'Only card purchases can be disputed.';
    }
    if (now.difference(t.date).inDays > window) {
      return 'Purchases can be disputed for $window days.';
    }
    if (disputes.any((d) => d.transactionId == t.id && !d.isClosed)) {
      return 'You already reported this purchase.';
    }
    return null;
  }

  Dispute closed() => Dispute(
    id: id,
    transactionId: transactionId,
    reason: reason,
    openedAt: openedAt,
    details: details,
    isClosed: true,
  );

  @override
  List<Object?> get props => [
    id,
    transactionId,
    reason,
    openedAt,
    details,
    isClosed,
  ];
}
