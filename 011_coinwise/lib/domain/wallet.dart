import 'package:coinwise/core/core.dart';

enum WalletType {
  checking('Checking'),
  savings('Savings'),
  credit('Credit card'),
  cash('Cash');

  const WalletType(this.label);

  final String label;
}

/// An account whose balance follows its entries and transfers.
class Wallet extends Entity {
  const Wallet({
    required this.id,
    required this.name,
    required this.type,
    required this.openingBalance,
    this.creditLimit = 0,
    this.isArchived = false,
  });

  @override
  final String id;
  final String name;
  final WalletType type;

  /// Balance before the first recorded entry. Negative for money owed.
  final double openingBalance;

  /// Only meaningful for credit cards.
  final double creditLimit;
  final bool isArchived;

  bool get isCredit => type == WalletType.credit;

  Wallet copyWith({bool? isArchived}) => Wallet(
    id: id,
    name: name,
    type: type,
    openingBalance: openingBalance,
    creditLimit: creditLimit,
    isArchived: isArchived ?? this.isArchived,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    type,
    openingBalance,
    creditLimit,
    isArchived,
  ];
}

/// Money moved between two of the user's own accounts. Never counts as income
/// or spending.
class Transfer extends Entity {
  const Transfer({
    required this.id,
    required this.fromId,
    required this.toId,
    required this.amount,
    required this.date,
    this.note = '',
  });

  @override
  final String id;
  final String fromId;
  final String toId;
  final double amount;
  final DateTime date;
  final String note;

  /// Effect on the balance of [walletId].
  double effectOn(String walletId) =>
      (toId == walletId ? amount : 0) - (fromId == walletId ? amount : 0);

  @override
  List<Object?> get props => [id, fromId, toId, amount, date, note];
}
