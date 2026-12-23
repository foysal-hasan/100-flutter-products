import 'package:vaultbank/core/core.dart';

import 'transaction.dart';

enum TransactionSort {
  newest('Newest'),
  oldest('Oldest'),
  largest('Largest');

  const TransactionSort(this.label);

  final String label;
}

/// Search and filter criteria of the history.
class TransactionFilter extends Equatable {
  const TransactionFilter({
    this.query = '',
    this.category,
    this.accountId,
    this.cardId,
    this.days,
    this.minAmount,
    this.sort = TransactionSort.newest,
  });

  final String query;
  final String? category;
  final String? accountId;
  final String? cardId;

  /// Only the last [days] days.
  final int? days;
  final double? minAmount;
  final TransactionSort sort;

  /// Criteria set in the filter sheet.
  int get activeCount => [
    accountId,
    cardId,
    days,
    minAmount,
  ].where((criterion) => criterion != null).length;

  List<BankTransaction> apply(Iterable<BankTransaction> items, DateTime now) {
    final since = days == null ? null : now.subtract(Duration(days: days!));
    return items
        .where(
          (t) =>
              t.matches(query) &&
              (category == null || t.category == category) &&
              (accountId == null || t.accountId == accountId) &&
              (cardId == null || t.cardId == cardId) &&
              (since == null || t.date.isAfter(since)) &&
              (minAmount == null || t.amount.abs() >= minAmount!),
        )
        .toList()
      ..sort(
        (a, b) => switch (sort) {
          TransactionSort.newest => b.date.compareTo(a.date),
          TransactionSort.oldest => a.date.compareTo(b.date),
          TransactionSort.largest => b.amount.abs().compareTo(a.amount.abs()),
        },
      );
  }

  TransactionFilter withQuery(String query) => TransactionFilter(
    query: query,
    category: category,
    accountId: accountId,
    cardId: cardId,
    days: days,
    minAmount: minAmount,
    sort: sort,
  );

  TransactionFilter withCategory(String? category) => TransactionFilter(
    query: query,
    category: category,
    accountId: accountId,
    cardId: cardId,
    days: days,
    minAmount: minAmount,
    sort: sort,
  );

  @override
  List<Object?> get props => [
    query,
    category,
    accountId,
    cardId,
    days,
    minAmount,
    sort,
  ];
}
