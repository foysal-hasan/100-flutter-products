import 'package:coinwise/core/core.dart';

/// Money coming in or going out of one account.
class Entry extends Entity {
  const Entry({
    required this.id,
    required this.title,
    required this.amount,
    required this.categoryId,
    required this.walletId,
    required this.date,
    this.isIncome = false,
    this.note = '',
    this.receipt = '',
    this.ruleId,
  });

  @override
  final String id;

  /// Merchant or payer.
  final String title;

  /// Always positive; [isIncome] decides the direction.
  final double amount;
  final String categoryId;
  final String walletId;
  final DateTime date;
  final bool isIncome;
  final String note;

  /// Receipt or invoice number, kept for returns and reimbursements.
  final String receipt;

  /// Recurring rule that created this entry.
  final String? ruleId;

  double get signedAmount => isIncome ? amount : -amount;

  Entry copyWith({
    String? title,
    double? amount,
    String? categoryId,
    String? walletId,
    DateTime? date,
    String? note,
    String? receipt,
  }) => Entry(
    id: id,
    title: title ?? this.title,
    amount: amount ?? this.amount,
    categoryId: categoryId ?? this.categoryId,
    walletId: walletId ?? this.walletId,
    date: date ?? this.date,
    isIncome: isIncome,
    note: note ?? this.note,
    receipt: receipt ?? this.receipt,
    ruleId: ruleId,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    amount,
    categoryId,
    walletId,
    date,
    isIncome,
    note,
    receipt,
    ruleId,
  ];
}
